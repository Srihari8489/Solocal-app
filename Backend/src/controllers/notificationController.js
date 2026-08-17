const { getDB } = require('../config/db');
const { sendFCMNotification } = require('../config/firebase');

async function registerToken(req, res) {
  try {
    const { fcmToken, deviceType = 'android', userId = 'default_customer' } = req.body;

    if (!fcmToken) {
      return res.status(400).json({ success: false, message: 'fcmToken is required' });
    }

    const db = getDB();
    db.registerToken(fcmToken, deviceType, userId);

    console.log(`[Token] Registered/Updated FCM token: ${fcmToken.substring(0, 15)}...`);

    return res.status(200).json({
      success: true,
      message: 'FCM token registered successfully'
    });
  } catch (error) {
    console.error('[Token Error]', error);
    return res.status(500).json({ success: false, error: error.message });
  }
}

async function getTokens(req, res) {
  try {
    const db = getDB();
    const tokens = db.getTokens();
    return res.status(200).json({ success: true, count: tokens.length, tokens });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
}

async function sendTestNotification(req, res) {
  try {
    const { title = 'SouLocal Test', body = 'This is a test notification from SouLocal server', data = {} } = req.body;
    const db = getDB();
    const tokens = db.getTokens();

    if (!tokens || tokens.length === 0) {
      return res.status(200).json({
        success: true,
        message: 'No device tokens registered yet. Notification simulated on server console.'
      });
    }

    const results = [];
    for (const t of tokens) {
      const resNotification = await sendFCMNotification(t.token, { title, body, data });
      results.push({ token: t.token.substring(0, 10) + '...', ...resNotification });
    }

    return res.status(200).json({ success: true, sentTo: tokens.length, results });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
}

module.exports = {
  registerToken,
  getTokens,
  sendTestNotification
};
