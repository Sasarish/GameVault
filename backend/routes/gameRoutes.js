// routes for games controller - all URLs start with /api/games
const express = require('express');
const {
  getGames, getGameById, createGame, updateGame, deleteGame,
} = require('../controllers/gameController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

const router = express.Router();

// Only a logged-in user can read these routes
router.get('/', protect, getGames);
router.get('/:id', protect, getGameById);

// Only the admin can change data
router.post('/', protect, adminOnly, createGame);
router.put('/:id', protect, adminOnly, updateGame);
router.delete('/:id', protect, adminOnly, deleteGame);

module.exports = router;