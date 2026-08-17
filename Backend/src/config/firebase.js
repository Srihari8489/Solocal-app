const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

let isFirebaseInitialized = false;

function resolveServiceAccountPath() {
  const candidates = [
    process.env.FIREBASE_CREDENTIALS_PATH ? path.resolve(process.cwd(), process.env.FIREBASE_CREDENTIALS_PATH) : null,
    process.env.FIREBASE_CREDENTIALS_PATH ? path.resolve(__dirname, '..', '..', process.env.FIREBASE_CREDENTIALS_PATH) : null,
    path.join(process.cwd(), 'serviceAccountKey.json'),
    path.join(__dirname, '../../serviceAccountKey.json'),
    path.join(__dirname, '../serviceAccountKey.json'),
    path.join(__dirname, 'serviceAccountKey.json'),
  ].filter(Boolean);

  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) {
      return candidate;
    }
  }
  return null;
}

function initFirebase() {
  const serviceAccountPath = resolveServiceAccountPath();

  if (serviceAccountPath) {
    try {
      const fileContent = fs.readFileSync(serviceAccountPath, 'utf8');
      const serviceAccount = JSON.parse(fileContent);

      if (serviceAccount.type === 'service_account' && serviceAccount.project_id) {
        admin.initializeApp({
          credential: admin.credential.cert(serviceAccount)
        });
        isFirebaseInitialized = true;
        console.log(`[Firebase] Firebase Admin SDK initialized successfully using ${path.basename(serviceAccountPath)}.`);
      } else {
        console.log('[Firebase] Note: The file at serviceAccountKey.json is a client config rather than a Firebase Admin Service Account key.');
        console.log('[Firebase] FCM notifications will run in mock / logged mode.');
      }
    } catch (err) {
      console.error('[Firebase] Failed to initialize Firebase Admin SDK:', err.message);
    }
  } else if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    try {
      const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount)
      });
      isFirebaseInitialized = true;
      console.log('[Firebase] Firebase Admin SDK initialized from env JSON.');
    } catch (err) {
      console.error('[Firebase] Failed to initialize Firebase from env:', err.message);
    }
  } else {
    console.log('[Firebase] Note: serviceAccountKey.json not found. FCM notifications will run in mock / logged mode until credentials are provided.');
  }
}

initFirebase();

/**
 * Send FCM notification to specific token or list of tokens
 */
async function sendFCMNotification(fcmToken, { title, body, data = {} }) {
  console.log(`[FCM Push] Target: ${fcmToken ? fcmToken.substring(0, 15) + '...' : 'ALL_DEVICES'} | Title: "${title}" | Body: "${body}"`);

  if (!isFirebaseInitialized || !fcmToken) {
    console.log('[FCM Push Mock] Notification logged (Firebase credentials or token pending).');
    return { success: true, mocked: true, message: 'Notification simulated successfully' };
  }

  const message = {
    notification: {
      title,
      body
    },
    data: {
      ...data,
      click_action: 'FLUTTER_NOTIFICATION_CLICK'
    },
    token: fcmToken
  };

  try {
    const response = await admin.messaging().send(message);
    console.log('[FCM Push Success] Response ID:', response);
    return { success: true, messageId: response };
  } catch (error) {
    console.error('[FCM Push Error]:', error.message);
    return { success: false, error: error.message };
  }
}

module.exports = {
  admin,
  sendFCMNotification,
  isFirebaseInitialized: () => isFirebaseInitialized
};
