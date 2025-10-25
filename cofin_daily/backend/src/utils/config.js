// CoFin Daily Backend - Configuration
require('dotenv').config();

module.exports = {
  env: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT, 10) || 8000,
  
  redis: {
    host: process.env.REDIS_HOST || 'localhost',
    port: parseInt(process.env.REDIS_PORT, 10) || 6379,
  },
  
  postgres: {
    host: process.env.POSTGRES_HOST || 'localhost',
    port: parseInt(process.env.POSTGRES_PORT, 10) || 5432,
    database: process.env.POSTGRES_DB || 'cofin_daily',
    user: process.env.POSTGRES_USER || 'cofin_daily',
    password: process.env.POSTGRES_PASSWORD || 'password',
  },
  
  cors: {
    origin: process.env.CORS_ORIGIN || '*',
  },
  
  rateLimit: {
    windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS, 10) || 900000, // 15 minutes
    maxRequests: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS, 10) || 100,
  },
  
  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key',
    expiresIn: '7d',
  },
  
  apiKeys: {
    finnhub: process.env.FINNHUB_API_KEY || '',
    coingecko: process.env.COINGECKO_API_KEY || '',
    alphaVantage: process.env.ALPHA_VANTAGE_API_KEY || '',
  },
  
  logging: {
    level: process.env.LOG_LEVEL || 'info',
  },
};
