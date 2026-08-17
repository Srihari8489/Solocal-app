const express = require('express');
const router = express.Router();
const { createOrder, updateOrderStatus, getOrder, listOrders } = require('../controllers/orderController');

// POST /api/orders
router.post('/', createOrder);

// GET /api/orders
router.get('/', listOrders);

// GET /api/orders/:orderId
router.get('/:orderId', getOrder);

// PUT /api/orders/:orderId/status (Section 30)
router.put('/:orderId/status', updateOrderStatus);

module.exports = router;
