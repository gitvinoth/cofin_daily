// CoFin Daily Backend - Main Server
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const helmet = require('helmet');
const cors = require('cors');
const compression = require('compression');
const rateLimit = require('express-rate-limit');
const prometheusMiddleware = require('express-prometheus-middleware');
const Redis = require('ioredis');
const { Pool } = require('pg');
const logger = require('./utils/logger');
const config = require('./utils/config');

// Initialize Express app
const app = express();
const server = http.createServer(app);

// Initialize Socket.IO
const io = new Server(server, {
  cors: {
    origin: config.cors.origin,
    methods: ['GET', 'POST'],
    credentials: true
  },
  path: '/ws',
  transports: ['websocket', 'polling']
});

// Initialize Redis
const redis = new Redis({
  host: config.redis.host,
  port: config.redis.port,
  retryStrategy: (times) => {
    const delay = Math.min(times * 50, 2000);
    return delay;
  }
});

const redisPub = new Redis({
  host: config.redis.host,
  port: config.redis.port
});

const redisSub = new Redis({
  host: config.redis.host,
  port: config.redis.port
});

// Initialize PostgreSQL connection pool
const pool = new Pool({
  host: config.postgres.host,
  port: config.postgres.port,
  database: config.postgres.database,
  user: config.postgres.user,
  password: config.postgres.password,
  max: 20,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Middleware
app.use(helmet());
app.use(cors({
  origin: config.cors.origin,
  credentials: true
}));
app.use(compression());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Prometheus metrics
app.use(prometheusMiddleware({
  metricsPath: '/metrics',
  collectDefaultMetrics: true,
  requestDurationBuckets: [0.1, 0.5, 1, 1.5, 2, 3, 5, 10],
}));

// Rate limiting
const limiter = rateLimit({
  windowMs: config.rateLimit.windowMs,
  max: config.rateLimit.maxRequests,
  message: 'Too many requests from this IP, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
});

app.use('/api/', limiter);

// Request logging
app.use((req, res, next) => {
  logger.info(`${req.method} ${req.path}`, {
    ip: req.ip,
    userAgent: req.get('user-agent')
  });
  next();
});

// Health check endpoint
app.get('/health', async (req, res) => {
  try {
    // Check Redis
    await redis.ping();
    
    // Check PostgreSQL
    await pool.query('SELECT 1');
    
    res.status(200).json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      services: {
        redis: 'connected',
        postgres: 'connected',
        websocket: io.engine.clientsCount + ' clients'
      }
    });
  } catch (error) {
    logger.error('Health check failed', error);
    res.status(503).json({
      status: 'unhealthy',
      error: error.message
    });
  }
});

// Readiness check endpoint
app.get('/ready', async (req, res) => {
  try {
    await redis.ping();
    await pool.query('SELECT 1');
    res.status(200).json({ status: 'ready' });
  } catch (error) {
    res.status(503).json({ status: 'not ready', error: error.message });
  }
});

// API Routes
app.use('/api/prices', require('./api/prices'));
app.use('/api/portfolio', require('./api/portfolio'));
app.use('/api/alerts', require('./api/alerts'));
app.use('/api/user', require('./api/user'));

// WebSocket connection handling
io.on('connection', (socket) => {
  logger.info('Client connected', { socketId: socket.id });
  
  // Subscribe to price updates
  socket.on('subscribe', async (symbols) => {
    try {
      logger.info('Client subscribing to symbols', { socketId: socket.id, symbols });
      
      // Join rooms for each symbol
      symbols.forEach(symbol => {
        socket.join(`price:${symbol}`);
      });
      
      // Send current prices
      const prices = await Promise.all(
        symbols.map(symbol => redis.get(`price:${symbol}`))
      );
      
      socket.emit('initial_prices', symbols.map((symbol, index) => ({
        symbol,
        data: prices[index] ? JSON.parse(prices[index]) : null
      })));
      
    } catch (error) {
      logger.error('Subscribe error', { error: error.message, socketId: socket.id });
      socket.emit('error', { message: 'Failed to subscribe' });
    }
  });
  
  // Unsubscribe from updates
  socket.on('unsubscribe', (symbols) => {
    logger.info('Client unsubscribing', { socketId: socket.id, symbols });
    symbols.forEach(symbol => {
      socket.leave(`price:${symbol}`);
    });
  });
  
  // Handle disconnection
  socket.on('disconnect', () => {
    logger.info('Client disconnected', { socketId: socket.id });
  });
  
  // Handle errors
  socket.on('error', (error) => {
    logger.error('Socket error', { error: error.message, socketId: socket.id });
  });
});

// Subscribe to Redis pub/sub for real-time updates
redisSub.subscribe('price_updates', (err) => {
  if (err) {
    logger.error('Failed to subscribe to Redis channel', err);
  } else {
    logger.info('Subscribed to price_updates channel');
  }
});

// Handle incoming price updates from Redis
redisSub.on('message', (channel, message) => {
  try {
    if (channel === 'price_updates') {
      const update = JSON.parse(message);
      
      // Emit to all clients subscribed to this symbol
      io.to(`price:${update.symbol}`).emit('price_update', update);
      
      // Cache the latest price
      redis.setex(`price:${update.symbol}`, 300, JSON.stringify(update));
    }
  } catch (error) {
    logger.error('Error processing price update', error);
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error('Unhandled error', {
    error: err.message,
    stack: err.stack,
    path: req.path
  });
  
  res.status(err.status || 500).json({
    error: {
      message: err.message || 'Internal server error',
      ...(config.env === 'development' && { stack: err.stack })
    }
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: {
      message: 'Endpoint not found'
    }
  });
});

// Graceful shutdown
const gracefulShutdown = async () => {
  logger.info('Shutting down gracefully...');
  
  server.close(() => {
    logger.info('HTTP server closed');
  });
  
  io.close(() => {
    logger.info('Socket.IO closed');
  });
  
  await redis.quit();
  await redisPub.quit();
  await redisSub.quit();
  await pool.end();
  
  logger.info('All connections closed');
  process.exit(0);
};

process.on('SIGTERM', gracefulShutdown);
process.on('SIGINT', gracefulShutdown);

// Start server
const PORT = config.port;
server.listen(PORT, () => {
  logger.info(`CoFin Daily Backend started on port ${PORT}`, {
    env: config.env,
    nodeVersion: process.version
  });
});

// Export for testing
module.exports = { app, server, io };
