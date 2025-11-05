const express = require('express');
const router = express.Router();
const executeController = require('../controllers/executeController');
const { optionalAuth } = require('../middleware/auth');

router.post('/', optionalAuth, executeController.execute);
router.get('/usage', optionalAuth, executeController.getUsageStats);

module.exports = router;
