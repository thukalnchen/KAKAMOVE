const express = require('express');
const { getProfile, updateProfile, changePassword } = require('../controllers/authController');

const router = express.Router();

// Get user profile
router.get('/profile', getProfile);

// Update user profile
router.put('/profile', updateProfile);

// Change password (route này đã được bảo vệ bởi authenticateToken ở server.js)
router.put('/password', changePassword);

module.exports = router;
