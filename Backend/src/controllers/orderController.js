const { getDB } = require('../config/db');
const { sendFCMNotification } = require('../config/firebase');

// Standardized Order Status Messages (Section 25)
const STATUS_MESSAGES = {
  ORDER_PLACED: (id) => `Your order #${id} has been placed successfully.`,
  ORDER_CONFIRMED: () => `Your order has been confirmed by the store.`,
  STORE_PREPARING: () => `Your order is being prepared.`,
  READY_FOR_DELIVERY: () => `Your order is ready for delivery.`,
  OUT_FOR_DELIVERY: () => `Your order is on the way.`,
  DELIVERED: () => `Your order has been delivered successfully.`
};

const STATUS_KEYS = [
  'ORDER_PLACED',
  'ORDER_CONFIRMED',
  'STORE_PREPARING',
  'READY_FOR_DELIVERY',
  'OUT_FOR_DELIVERY',
  'DELIVERED'
];

function normalizeStatus(status) {
  if (!status) return 'ORDER_PLACED';
  const clean = status.trim().toUpperCase().replace(/\s+/g, '_');
  if (STATUS_KEYS.includes(clean)) return clean;
  if (clean === 'PLACED') return 'ORDER_PLACED';
  if (clean === 'CONFIRMED') return 'ORDER_CONFIRMED';
  if (clean === 'PREPARING' || clean === 'PREPARATION') return 'STORE_PREPARING';
  if (clean === 'READY') return 'READY_FOR_DELIVERY';
  if (clean === 'OUT_FOR_DELIVERY' || clean === 'ON_THE_WAY') return 'OUT_FOR_DELIVERY';
  if (clean === 'DELIVERED' || clean === 'COMPLETED') return 'DELIVERED';
  return clean;
}

/**
 * Create a new order
 * POST /api/orders
 */
async function createOrder(req, res) {
  try {
    const {
      orderId,
      customerName = 'Customer',
      customerPhone = '',
      deliveryAddress = '',
      landmark = '',
      deliveryInstructions = '',
      paymentMethod = 'Cash on Delivery',
      storeId = '',
      storeName = '',
      items = [],
      subtotal = 0,
      productDiscount = 0,
      couponCode = '',
      couponDiscount = 0,
      deliveryCharge = 0,
      deliveryTip = 0,
      finalTotal = 0,
      expectedDelivery = '30-45 mins'
    } = req.body;

    if (!orderId) {
      return res.status(400).json({ success: false, message: 'orderId is required' });
    }

    const db = getDB();
    const status = 'ORDER_PLACED';

    const orderRecord = db.createOrder({
      orderId,
      customerName,
      customerPhone,
      deliveryAddress,
      landmark,
      deliveryInstructions,
      paymentMethod,
      storeId,
      storeName,
      items,
      subtotal,
      productDiscount,
      couponCode,
      couponDiscount,
      deliveryCharge,
      deliveryTip,
      finalTotal,
      status,
      expectedDelivery
    });

    // Send FCM push notification for Order Placed
    const msgBody = STATUS_MESSAGES.ORDER_PLACED(orderId);
    const tokens = db.getTokens();
    const uniqueTokens = Array.from(new Set((tokens || []).map(t => t.token).filter(Boolean)));

    if (uniqueTokens.length > 0) {
      for (const token of uniqueTokens) {
        await sendFCMNotification(token, {
          title: 'SouLocal',
          body: msgBody,
          data: {
            type: 'ORDER_STATUS',
            orderId: orderId,
            status: status
          }
        });
      }
    }

    return res.status(201).json({
      success: true,
      message: 'Order created successfully',
      order: orderRecord
    });
  } catch (error) {
    console.error('[Create Order Error]', error);
    return res.status(500).json({ success: false, error: error.message });
  }
}

/**
 * Update order status and trigger FCM push notification
 * PUT /api/orders/:orderId/status
 */
async function updateOrderStatus(req, res) {
  try {
    const { orderId } = req.params;
    const { status: rawStatus, note } = req.body;

    if (!orderId || !rawStatus) {
      return res.status(400).json({ success: false, message: 'orderId and status are required' });
    }

    const status = normalizeStatus(rawStatus);
    const db = getDB();

    const order = db.updateOrderStatus(orderId, status, note);

    // Build notification message based on requirements
    let msgBody = '';
    if (status === 'ORDER_PLACED') {
      msgBody = STATUS_MESSAGES.ORDER_PLACED(orderId);
    } else if (STATUS_MESSAGES[status]) {
      msgBody = STATUS_MESSAGES[status]();
    } else {
      msgBody = `Order #${orderId} status updated to ${status}.`;
    }

    // Find all tokens and dispatch notification
    const tokens = db.getTokens();
    const uniqueTokens = Array.from(new Set((tokens || []).map(t => t.token).filter(Boolean)));
    const fcmResults = [];

    if (uniqueTokens.length > 0) {
      for (const token of uniqueTokens) {
        const result = await sendFCMNotification(token, {
          title: 'SouLocal',
          body: msgBody,
          data: {
            type: 'ORDER_STATUS',
            orderId: orderId,
            status: status
          }
        });
        fcmResults.push(result);
      }
    }

    return res.status(200).json({
      success: true,
      message: `Order status updated to ${status}`,
      orderId,
      status,
      notificationMessage: msgBody,
      fcmSentCount: tokens.length,
      fcmResults,
      order
    });
  } catch (error) {
    console.error('[Update Order Status Error]', error);
    return res.status(500).json({ success: false, error: error.message });
  }
}

/**
 * Get order details by ID
 * GET /api/orders/:orderId
 */
async function getOrder(req, res) {
  try {
    const { orderId } = req.params;
    const db = getDB();
    const order = db.getOrder(orderId);

    if (!order) {
      return res.status(404).json({ success: false, message: 'Order not found' });
    }

    return res.status(200).json({
      success: true,
      order
    });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
}

/**
 * List all orders
 * GET /api/orders
 */
async function listOrders(req, res) {
  try {
    const db = getDB();
    const orders = db.listOrders();
    return res.status(200).json({ success: true, count: orders.length, orders });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
}

module.exports = {
  createOrder,
  updateOrderStatus,
  getOrder,
  listOrders
};
