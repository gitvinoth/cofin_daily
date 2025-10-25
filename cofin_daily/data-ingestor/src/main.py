#!/usr/bin/env python3
"""
CoFin Daily Data Ingestor - Main Script
Collects real-time financial data from Finnhub and CoinGecko
"""

import os
import json
import time
import logging
import asyncio
import websockets
import requests
import redis
import psycopg2
from datetime import datetime
from prometheus_client import Counter, Gauge, start_http_server
from threading import Thread

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Prometheus metrics
price_updates_total = Counter('price_updates_total', 'Total price updates', ['source', 'asset_type'])
websocket_connections = Gauge('websocket_connections', 'Active WebSocket connections')
api_requests_total = Counter('api_requests_total', 'Total API requests', ['source', 'status'])
last_update_time = Gauge('last_update_time', 'Timestamp of last update', ['source'])

# Configuration from environment
REDIS_HOST = os.getenv('REDIS_HOST', 'localhost')
REDIS_PORT = int(os.getenv('REDIS_PORT', 6379))
POSTGRES_HOST = os.getenv('POSTGRES_HOST', 'localhost')
POSTGRES_PORT = int(os.getenv('POSTGRES_PORT', 5432))
POSTGRES_DB = os.getenv('POSTGRES_DB', 'cofin_daily')
POSTGRES_USER = os.getenv('POSTGRES_USER', 'cofin_daily')
POSTGRES_PASSWORD = os.getenv('POSTGRES_PASSWORD', 'password')

FINNHUB_API_KEY = os.getenv('FINNHUB_API_KEY', '')
COINGECKO_API_KEY = os.getenv('COINGECKO_API_KEY', '')

CRYPTO_SYMBOLS = os.getenv('CRYPTO_SYMBOLS', 'BTC-USD,ETH-USD,BNB-USD').split(',')
STOCK_SYMBOLS = os.getenv('STOCK_SYMBOLS', 'AAPL,GOOGL,MSFT').split(',')
FOREX_SYMBOLS = os.getenv('FOREX_SYMBOLS', 'EUR/USD,GBP/USD').split(',')

COINGECKO_POLL_INTERVAL = int(os.getenv('COINGECKO_POLL_INTERVAL', 120))

class DataIngestor:
    def __init__(self):
        self.redis_client = redis.Redis(host=REDIS_HOST, port=REDIS_PORT, decode_responses=True)
        self.db_conn = None
        self.connect_db()
        
    def connect_db(self):
        """Connect to PostgreSQL"""
        try:
            self.db_conn = psycopg2.connect(
                host=POSTGRES_HOST,
                port=POSTGRES_PORT,
                database=POSTGRES_DB,
                user=POSTGRES_USER,
                password=POSTGRES_PASSWORD
            )
            logger.info("Connected to PostgreSQL")
        except Exception as e:
            logger.error(f"Failed to connect to PostgreSQL: {e}")
            raise
    
    def store_price(self, symbol, asset_type, price, volume=0, market_cap=0, change_24h=0):
        """Store price data in PostgreSQL and Redis"""
        try:
            cursor = self.db_conn.cursor()
            
            # Insert into TimescaleDB
            cursor.execute("""
                INSERT INTO price_data (time, symbol, asset_type, price, volume, market_cap, change_24h)
                VALUES (NOW(), %s, %s, %s, %s, %s, %s)
            """, (symbol, asset_type, price, volume, market_cap, change_24h))
            
            self.db_conn.commit()
            cursor.close()
            
            # Publish to Redis for real-time updates
            update_data = {
                'symbol': symbol,
                'asset_type': asset_type,
                'price': float(price),
                'volume': float(volume),
                'change_24h': float(change_24h),
                'timestamp': datetime.utcnow().isoformat()
            }
            
            self.redis_client.publish('price_updates', json.dumps(update_data))
            self.redis_client.setex(f'price:{symbol}', 300, json.dumps(update_data))
            
            price_updates_total.labels(source='store', asset_type=asset_type).inc()
            
        except Exception as e:
            logger.error(f"Error storing price for {symbol}: {e}")
            self.db_conn.rollback()
    
    async def finnhub_websocket(self):
        """Connect to Finnhub WebSocket for real-time stock/forex/crypto data"""
        uri = f"wss://ws.finnhub.io?token={FINNHUB_API_KEY}"
        
        while True:
            try:
                async with websockets.connect(uri) as websocket:
                    logger.info("Connected to Finnhub WebSocket")
                    websocket_connections.inc()
                    
                    # Subscribe to symbols
                    for symbol in CRYPTO_SYMBOLS:
                        await websocket.send(json.dumps({'type': 'subscribe', 'symbol': f'BINANCE:{symbol}'}))
                        logger.info(f"Subscribed to crypto: {symbol}")
                    
                    for symbol in STOCK_SYMBOLS:
                        await websocket.send(json.dumps({'type': 'subscribe', 'symbol': symbol}))
                        logger.info(f"Subscribed to stock: {symbol}")
                    
                    for symbol in FOREX_SYMBOLS:
                        forex_symbol = symbol.replace('/', '')
                        await websocket.send(json.dumps({'type': 'subscribe', 'symbol': f'OANDA:{forex_symbol}'}))
                        logger.info(f"Subscribed to forex: {symbol}")
                    
                    # Receive messages
                    while True:
                        message = await websocket.recv()
                        data = json.loads(message)
                        
                        if data.get('type') == 'trade' and 'data' in data:
                            for trade in data['data']:
                                symbol = trade.get('s', '')
                                price = trade.get('p', 0)
                                volume = trade.get('v', 0)
                                
                                # Determine asset type
                                if symbol.startswith('BINANCE:'):
                                    asset_type = 'crypto'
                                    symbol = symbol.replace('BINANCE:', '')
                                elif symbol.startswith('OANDA:'):
                                    asset_type = 'forex'
                                    symbol = symbol.replace('OANDA:', '')
                                else:
                                    asset_type = 'stock'
                                
                                self.store_price(symbol, asset_type, price, volume)
                                last_update_time.labels(source='finnhub').set(time.time())
                        
            except websockets.exceptions.ConnectionClosed:
                logger.warning("Finnhub WebSocket connection closed, reconnecting...")
                websocket_connections.dec()
                await asyncio.sleep(5)
            except Exception as e:
                logger.error(f"Error in Finnhub WebSocket: {e}")
                await asyncio.sleep(5)
    
    def fetch_coingecko_prices(self):
        """Fetch cryptocurrency prices from CoinGecko REST API"""
        try:
            # Get top cryptocurrencies
            url = "https://api.coingecko.com/api/v3/coins/markets"
            params = {
                'vs_currency': 'usd',
                'order': 'market_cap_desc',
                'per_page': 100,
                'page': 1,
                'sparkline': False,
                'x_cg_demo_api_key': COINGECKO_API_KEY
            }
            
            response = requests.get(url, params=params, timeout=10)
            
            if response.status_code == 200:
                data = response.json()
                
                for coin in data:
                    symbol = coin['symbol'].upper() + '-USD'
                    price = coin['current_price']
                    volume = coin['total_volume']
                    market_cap = coin['market_cap']
                    change_24h = coin['price_change_percentage_24h']
                    
                    self.store_price(symbol, 'crypto', price, volume, market_cap, change_24h)
                
                logger.info(f"Fetched {len(data)} cryptocurrencies from CoinGecko")
                api_requests_total.labels(source='coingecko', status='success').inc()
                last_update_time.labels(source='coingecko').set(time.time())
            else:
                logger.error(f"CoinGecko API error: {response.status_code}")
                api_requests_total.labels(source='coingecko', status='error').inc()
                
        except Exception as e:
            logger.error(f"Error fetching CoinGecko prices: {e}")
            api_requests_total.labels(source='coingecko', status='error').inc()
    
    def coingecko_polling_loop(self):
        """Continuously poll CoinGecko API"""
        while True:
            self.fetch_coingecko_prices()
            time.sleep(COINGECKO_POLL_INTERVAL)
    
    def start(self):
        """Start all data ingestion processes"""
        logger.info("Starting CoFin Daily Data Ingestor")
        
        # Start Prometheus metrics server
        start_http_server(9090)
        logger.info("Prometheus metrics server started on port 9090")
        
        # Start CoinGecko polling in a separate thread
        coingecko_thread = Thread(target=self.coingecko_polling_loop, daemon=True)
        coingecko_thread.start()
        logger.info("CoinGecko polling thread started")
        
        # Start Finnhub WebSocket
        if FINNHUB_API_KEY:
            logger.info("Starting Finnhub WebSocket connection")
            asyncio.run(self.finnhub_websocket())
        else:
            logger.warning("FINNHUB_API_KEY not set, skipping WebSocket connection")
            # Keep the program running
            while True:
                time.sleep(60)

if __name__ == "__main__":
    ingestor = DataIngestor()
    ingestor.start()
