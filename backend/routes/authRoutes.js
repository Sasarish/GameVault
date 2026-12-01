
// Maps URLs to the controller functions
//All routes start with /api/auth
const express = require('express');
const { register, login, getMe } = require('../controllers/authController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.get('/me', protect, getMe);

router.get('/admin-check', protect, adminOnly, (req, res) => {
  res.json({ message: 'Welcome, admin' });
});

module.exports = router;