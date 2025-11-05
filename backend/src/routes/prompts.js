const express = require('express');
const router = express.Router();
const promptController = require('../controllers/promptController');
const { authMiddleware } = require('../middleware/auth');

router.post('/', authMiddleware, promptController.createPrompt);
router.get('/', authMiddleware, promptController.getPrompts);
router.get('/:id', authMiddleware, promptController.getPrompt);
router.put('/:id', authMiddleware, promptController.updatePrompt);
router.delete('/:id', authMiddleware, promptController.deletePrompt);
router.post('/import', authMiddleware, promptController.importPrompts);
router.get('/export/all', authMiddleware, promptController.exportPrompts);

module.exports = router;
