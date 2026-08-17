require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');

const notificationRoutes = require('./routes/notificationRoutes');
const orderRoutes = require('./routes/orderRoutes');
const { isFirebaseInitialized } = require('./config/firebase');

const app = express();
const PORT = process.env.PORT || 5000;

// Middlewares
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logger
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl}`);
  next();
});

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: 'OK',
    service: 'SouLocal Backend',
    timestamp: new Date().toISOString(),
    firebaseReady: isFirebaseInitialized()
  });
});

// Route registration
app.use('/api/notifications', notificationRoutes);
app.use('/api/orders', orderRoutes);

// Error Handler
app.use((err, req, res, next) => {
  console.error('[Unhandled Server Error]', err);
  res.status(500).json({
    success: false,
    message: 'Internal server error',
    error: err.message
  });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`=========================================`);
  console.log(`🚀 SouLocal Backend running on port ${PORT}`);
  console.log(`📡 Local: http://localhost:${PORT}`);
  console.log(`🔔 Firebase Admin SDK: ${isFirebaseInitialized() ? 'ACTIVE' : 'MOCK/LOG MODE'}`);
  console.log(`=========================================`);
});
