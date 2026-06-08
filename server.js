const express = require('express');
const admin = require('firebase-admin');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// Inisialisasi Firebase Admin (jika ada service account)
let isFirebaseInitialized = false;
try {
    const serviceAccount = require('./service-account-key.json');
    admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
    });
    isFirebaseInitialized = true;
    console.log('✅ Firebase initialized with service account');
} catch (error) {
    console.log('⚠️ Service account not found. Firebase messaging disabled.');
    console.log('   To enable push notifications, download service-account-key.json from Firebase Console');
}

// Health check endpoint
app.get('/health', (req, res) => {
    res.json({ 
        status: 'OK', 
        message: 'Server is running!',
        firebaseReady: isFirebaseInitialized,
        timestamp: new Date().toISOString()
    });
});

// Send notification to specific device
app.post('/send-notification', async (req, res) => {
    try {
        const { token, title, body, data } = req.body;
        
        console.log('📨 Received notification request:', { title, body, token: token?.substring(0, 20) + '...' });

        if (!token || !title || !body) {
            return res.status(400).json({ 
                error: 'Missing required fields: token, title, body' 
            });
        }

        if (!isFirebaseInitialized) {
            return res.status(500).json({ 
                error: 'Firebase not initialized. Please add service-account-key.json' 
            });
        }

        const message = {
            notification: {
                title: title,
                body: body,
            },
            data: data || {},
            token: token,
        };

        const response = await admin.messaging().send(message);
        console.log('✅ Notification sent successfully:', response);
        res.json({ success: true, messageId: response });
        
    } catch (error) {
        console.error('❌ Error sending notification:', error.message);
        res.status(500).json({ error: error.message });
    }
});

// Send to multiple devices
app.post('/send-to-multiple', async (req, res) => {
    try {
        const { tokens, title, body, data } = req.body;

        if (!tokens || tokens.length === 0) {
            return res.status(400).json({ error: 'No tokens provided' });
        }

        if (!isFirebaseInitialized) {
            return res.status(500).json({ 
                error: 'Firebase not initialized. Please add service-account-key.json' 
            });
        }

        const message = {
            notification: {
                title: title,
                body: body,
            },
            data: data || {},
            tokens: tokens,
        };

        const response = await admin.messaging().sendEachForMulticast(message);
        console.log(`✅ Sent to ${response.successCount}/${tokens.length} devices`);
        res.json({ 
            success: true, 
            successCount: response.successCount,
            failureCount: response.failureCount
        });
        
    } catch (error) {
        console.error('❌ Error sending multicast:', error.message);
        res.status(500).json({ error: error.message });
    }
});

// Get server info
app.get('/', (req, res) => {
    res.json({
        name: 'Push Notification Server',
        version: '2.0.0',
        firebaseReady: isFirebaseInitialized,
        endpoints: {
            health: 'GET /health',
            sendNotification: 'POST /send-notification',
            sendToMultiple: 'POST /send-to-multiple'
        }
    });
});

const PORT = 3000;
app.listen(PORT, () => {
    console.log(`
╔══════════════════════════════════════════════════╗
║     🚀 Push Notification Server Running         ║
╠══════════════════════════════════════════════════╣
║  Port: ${PORT}                                      ║
║  Firebase: ${isFirebaseInitialized ? '✅ Ready' : '⚠️ Not configured'}        ║
║  URL: http://localhost:${PORT}                      ║
╚══════════════════════════════════════════════════╝
    `);
});