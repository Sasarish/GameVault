// routes for wishlist Controller -  all URLs start with /api/wishlist
const express = require('express');
const {
  getWishlist, addToWishlist, removeFromWishlist,
} = require('../controllers/wishlistController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

//Every logged-in customer can access these routes
router.use(protect);

router.get('/', getWishlist);
router.post('/:gameId', addToWishlist);
router.delete('/:gameId', removeFromWishlist);

module.exports = router;