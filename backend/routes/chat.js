const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');
const { authenticateToken } = require('../middleware/auth');

// All chat routes require authentication
router.use(authenticateToken);

// Send message and get AI response
router.post('/message', chatController.sendMessage);

// Get chat history
router.get('/history', chatController.getChatHistory);

// Get chat session
router.get('/session', chatController.getOrCreateSession);

// Clear chat history
router.delete('/history', chatController.clearHistory);

// Get quick suggestions based on context
router.post('/suggestions', chatController.getQuickSuggestions);

module.exports = router;
