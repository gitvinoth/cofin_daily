// CoFin Daily Backend - Prices API
const express = require('express');
const router = express.Router();
const { Pool } = require('pg');
const Redis = require('ioredis');
const logger = require('../utils/logger');
const config = require('../utils/config');

const pool = new Pool({
  host: config.postgres.host,
  port: config.postgres.port,
  database: config.postgres.database,
  user: config.postgres.user,
  password: config.postgres.password,
});

const redis = new Redis({
  host: config.redis.host,
  port: config.redis.port,
});

// Get current price for a symbol
router.get('/current/:symbol', async (req, res) => {
  try {
    const { symbol } = req.params;
    
    // Try to get from cache first
    const cached = await redis.get(`price:${symbol}`);
    if (cached) {
      return res.json(JSON.parse(cached));
    }
    
    // If not in cache, get from database
    const result = await pool.query(
      'SELECT * FROM price_data WHERE symbol = $1 ORDER BY time DESC LIMIT 1',
      [symbol]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Symbol not found' });
    }
    
    const data = result.rows[0];
    
    // Cache for 30 seconds
    await redis.setex(`price:${symbol}`, 30, JSON.stringify(data));
    
    res.json(data);
  } catch (error) {
    logger.error('Error fetching current price', { error: error.message, symbol: req.params.symbol });
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get historical prices
router.get('/history/:symbol', async (req, res) => {
  try {
    const { symbol } = req.params;
    const { interval = '1h', limit = 100 } = req.query;
    
    const intervalMap = {
      '1m': '1 minute',
      '5m': '5 minutes',
      '15m': '15 minutes',
      '1h': '1 hour',
      '4h': '4 hours',
      '1d': '1 day',
    };
    
    const timeInterval = intervalMap[interval] || '1 hour';
    
    const result = await pool.query(`
      SELECT 
        time_bucket($1, time) AS bucket,
        symbol,
        asset_type,
        FIRST(price, time) as open,
        MAX(price) as high,
        MIN(price) as low,
        LAST(price, time) as close,
        SUM(volume) as volume
      FROM price_data
      WHERE symbol = $2
      GROUP BY bucket, symbol, asset_type
      ORDER BY bucket DESC
      LIMIT $3
    `, [timeInterval, symbol, parseInt(limit, 10)]);
    
    res.json(result.rows);
  } catch (error) {
    logger.error('Error fetching price history', { error: error.message, symbol: req.params.symbol });
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get multiple symbols
router.post('/batch', async (req, res) => {
  try {
    const { symbols } = req.body;
    
    if (!Array.isArray(symbols) || symbols.length === 0) {
      return res.status(400).json({ error: 'Symbols array is required' });
    }
    
    // Get from cache first
    const prices = await Promise.all(
      symbols.map(async (symbol) => {
        const cached = await redis.get(`price:${symbol}`);
        if (cached) {
          return JSON.parse(cached);
        }
        
        const result = await pool.query(
          'SELECT * FROM price_data WHERE symbol = $1 ORDER BY time DESC LIMIT 1',
          [symbol]
        );
        
        return result.rows[0] || null;
      })
    );
    
    res.json(prices.filter(p => p !== null));
  } catch (error) {
    logger.error('Error fetching batch prices', { error: error.message });
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get top gainers/losers
router.get('/movers', async (req, res) => {
  try {
    const { type = 'gainers', limit = 10 } = req.query;
    const order = type === 'gainers' ? 'DESC' : 'ASC';
    
    const result = await pool.query(`
      SELECT DISTINCT ON (symbol)
        symbol,
        asset_type,
        price,
        volume,
        change_24h,
        time
      FROM price_data
      WHERE time > NOW() - INTERVAL '1 day'
      ORDER BY symbol, time DESC
      LIMIT $1
    `, [parseInt(limit, 10)]);
    
    const sorted = result.rows.sort((a, b) => {
      return type === 'gainers' 
        ? b.change_24h - a.change_24h
        : a.change_24h - b.change_24h;
    });
    
    res.json(sorted);
  } catch (error) {
    logger.error('Error fetching movers', { error: error.message });
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
