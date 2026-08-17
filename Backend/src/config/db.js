const path = require('path');
const fs = require('fs');

let dbInstance = null;

class FileDatabase {
  constructor(filePath) {
    this.filePath = filePath;
    this.data = {
      device_tokens: [],
      orders: [],
      order_status_history: []
    };
    this.load();
  }

  load() {
    try {
      if (fs.existsSync(this.filePath)) {
        const raw = fs.readFileSync(this.filePath, 'utf8');
        this.data = JSON.parse(raw);
        if (!this.data.device_tokens) this.data.device_tokens = [];
        if (!this.data.orders) this.data.orders = [];
        if (!this.data.order_status_history) this.data.order_status_history = [];
      } else {
        this.save();
      }
    } catch (e) {
      console.error('[DB] Error loading database file:', e.message);
    }
  }

  save() {
    try {
      fs.writeFileSync(this.filePath, JSON.stringify(this.data, null, 2), 'utf8');
    } catch (e) {
      console.error('[DB] Error saving database file:', e.message);
    }
  }

  // Device Token Operations
  registerToken(token, deviceType = 'android', userId = 'default_customer') {
    const existingIndex = this.data.device_tokens.findIndex(t => t.token === token);
    const now = new Date().toISOString();
    if (existingIndex >= 0) {
      this.data.device_tokens[existingIndex].updated_at = now;
      this.data.device_tokens[existingIndex].device_type = deviceType;
      this.data.device_tokens[existingIndex].user_id = userId;
    } else {
      this.data.device_tokens.push({
        id: this.data.device_tokens.length + 1,
        token,
        device_type: deviceType,
        user_id: userId,
        created_at: now,
        updated_at: now
      });
    }
    this.save();
  }

  getTokens() {
    return [...this.data.device_tokens];
  }

  // Order Operations
  createOrder(orderData) {
    const now = new Date().toISOString();
    const existingIndex = this.data.orders.findIndex(o => o.order_id === orderData.orderId);
    
    const record = {
      order_id: orderData.orderId,
      customer_name: orderData.customerName || 'Customer',
      customer_phone: orderData.customerPhone || '',
      delivery_address: orderData.deliveryAddress || '',
      landmark: orderData.landmark || '',
      delivery_instructions: orderData.deliveryInstructions || '',
      payment_method: orderData.paymentMethod || 'Cash on Delivery',
      store_id: orderData.storeId || '',
      store_name: orderData.storeName || '',
      items: orderData.items || [],
      subtotal: orderData.subtotal || 0,
      product_discount: orderData.productDiscount || 0,
      coupon_code: orderData.couponCode || '',
      coupon_discount: orderData.couponDiscount || 0,
      delivery_charge: orderData.deliveryCharge || 0,
      delivery_tip: orderData.deliveryTip || 0,
      final_total: orderData.finalTotal || 0,
      status: orderData.status || 'ORDER_PLACED',
      expected_delivery: orderData.expectedDelivery || '30-45 mins',
      created_at: now,
      updated_at: now
    };

    if (existingIndex >= 0) {
      this.data.orders[existingIndex] = record;
    } else {
      this.data.orders.unshift(record);
    }

    // Add status history
    this.addStatusHistory(orderData.orderId, record.status, 'Order created');
    this.save();
    return record;
  }

  updateOrderStatus(orderId, status, note) {
    const now = new Date().toISOString();
    let order = this.data.orders.find(o => o.order_id === orderId);

    if (order) {
      order.status = status;
      order.updated_at = now;
    } else {
      // If order does not exist yet, create a shell
      order = {
        order_id: orderId,
        status: status,
        final_total: 0,
        items: [],
        created_at: now,
        updated_at: now
      };
      this.data.orders.unshift(order);
    }

    this.addStatusHistory(orderId, status, note || `Status changed to ${status}`);
    this.save();
    return order;
  }

  addStatusHistory(orderId, status, note) {
    const now = new Date().toISOString();
    this.data.order_status_history.push({
      id: this.data.order_status_history.length + 1,
      order_id: orderId,
      status: status,
      note: note || '',
      created_at: now
    });
  }

  getOrder(orderId) {
    const order = this.data.orders.find(o => o.order_id === orderId);
    if (!order) return null;
    const history = this.data.order_status_history.filter(h => h.order_id === orderId);
    return { ...order, history };
  }

  listOrders() {
    return [...this.data.orders];
  }
}

function initDatabase() {
  if (process.env.MYSQL_HOST) {
    console.log('[DB] Connecting to MySQL at', process.env.MYSQL_HOST);
    // MySQL handler here
  }
  const dbFile = path.join(__dirname, '../../soulocal_db.json');
  console.log('[DB] Initializing persistent JSON file database at:', dbFile);
  return new FileDatabase(dbFile);
}

function getDB() {
  if (!dbInstance) {
    dbInstance = initDatabase();
  }
  return dbInstance;
}

module.exports = { getDB };
