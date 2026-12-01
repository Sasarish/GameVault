// Every logged-in customers manages only their own wishlist .
const mongoose = require('mongoose');
const User = require('../models/User');
const Game = require('../models/Game');
const handleError = require('../utils/handleError');

// GET method for wishlist using user id
exports.getWishlist = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).populate('wishlist');
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json(user.wishlist);
  } catch (error) {
    handleError(res, error);
  }
};

// Adding a game to wishlist
exports.addToWishlist = async (req, res) => {
  try {
    const { gameId } = req.params;
    if (!mongoose.isValidObjectId(gameId)) {
      return res.status(400).json({ message: 'Invalid game id' });
    }
    if (!(await Game.exists({ _id: gameId }))) {
      return res.status(404).json({ message: 'Game not found' });
    }

    // make sure that not adding a game to wishlist which is already in the list to avoid duplicates
    const user = await User.findByIdAndUpdate(
      req.user.id,
      { $addToSet: { wishlist: gameId } },
      { new: true }
    ).populate('wishlist');

    res.json(user.wishlist);
  } catch (error) {
    handleError(res, error);
  }
};

// Remove a game from wishlist
exports.removeFromWishlist = async (req, res) => {
  try {
    const { gameId } = req.params;
    if (!mongoose.isValidObjectId(gameId)) {
      return res.status(400).json({ message: 'Invalid game id' });
    }

    // pull method removes the game from the list
    const user = await User.findByIdAndUpdate(
      req.user.id,
      { $pull: { wishlist: gameId } },
      { new: true }
    ).populate('wishlist');

    res.json(user.wishlist);
  } catch (error) {
    handleError(res, error);
  }
};