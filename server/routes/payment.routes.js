const express = require('express');
const router = express.Router();
const PaymentController = require('../controllers/PaymentController');
const { protectWithAppToken } = require('../middleware/appAuth');
const { can } = require('../middleware/rbac');

// All routes require authentication
router.use(protectWithAppToken);

// Payment routes
router.get('/payments', can('payment.read'), PaymentController.getAll);
router.get('/payments/stats', can('report.read'), PaymentController.getEarningsStats);
router.post('/payments', can('payment.create'), PaymentController.create);

// Invoice routes
router.get('/invoices', can('invoice.read'), PaymentController.getAllInvoices);
router.post('/invoices/generate', can('invoice.create'), PaymentController.generateInvoice);
router.get('/invoices/:id/download', can('invoice.read'), PaymentController.downloadInvoicePdf);
router.get('/invoices/:id', can('invoice.read'), PaymentController.getInvoice);

// Reports
router.get('/reports/revenue', can('report.read'), PaymentController.getRevenueReport);

module.exports = router;
