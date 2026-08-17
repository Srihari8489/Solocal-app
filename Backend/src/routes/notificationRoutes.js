const express = require('express');
const router = express.Router();
const { registerToken, getTokens, sendTestNotification } = require('../controllers/notificationController');

// POST /api/notifications/register-token (Section 27)
router.post('/register-token', registerToken);

// GET /api/notifications/tokens
router.get('/tokens', getTokens);

// POST /api/notifications/test
router.post('/test', sendTestNotification);

module.exports = router;
