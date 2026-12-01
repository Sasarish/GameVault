// routes for newsController  - all URLs start with /api/news
const express = require('express');
const {
  getNews, getNewsById, createNews, updateNews, deleteNews,
} = require('../controllers/newsController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/', protect, getNews);
router.get('/:id', protect, getNewsById);

router.post('/', protect, adminOnly, createNews);
router.put('/:id', protect, adminOnly, updateNews);
router.delete('/:id', protect, adminOnly, deleteNews);

module.exports = router;