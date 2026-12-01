
// CRUD and search,filter logic for games
const mongoose = require('mongoose');
const Game = require('../models/Game');
const User = require('../models/User');
const handleError = require('../utils/handleError');

// Makes user text safe to use inside a search pattern
const escapeRegex = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

// Only following fields may be set from the request body
const GAME_FIELDS = [
  'title', 'description', 'genre', 'platform', 'price',
  'rating', 'releaseDate', 'coverImage', 'purchaseUrl', 'isUpcoming',
];

// This function will copies only the allowed fields from the request body
const pickGameFields = (body) => {
  const data = {};
  GAME_FIELDS.forEach((field) => {
    if (body[field] !== undefined) data[field] = body[field];
  });
  return data;
};

// This function will throw an error message if a link field is not a valid web link, otherwise null
const checkUrls = (data) => {
  for (const field of ['coverImage', 'purchaseUrl']) {
    if (data[field] && !/^https?:\/\/\S+$/i.test(data[field])) {
      return field + ' must be a valid link starting with http:// or https://';
    }
  }
  return null;
};

// get function for games
exports.getGames = async (req, res) => {
  try {
    const { search, genre, platform, upcoming, sort } = req.query;
    const filter = {};

    // Case-insensitive "contains" search on the title
    if (search) filter.title = { $regex: escapeRegex(String(search)), $options: 'i' };
    // Case-insensitive exact match on genre and platform
    if (genre) filter.genre = new RegExp('^' + escapeRegex(String(genre)) + '$', 'i');
    if (platform) filter.platform = new RegExp('^' + escapeRegex(String(platform)) + '$', 'i');
    if (upcoming === 'true') filter.isUpcoming = true;
    if (upcoming === 'false') filter.isUpcoming = false;

    // Sorting games
    const sortOptions = {
      rating: { rating: -1 },
      price: { price: 1 },
      title: { title: 1 },
      release: { releaseDate: 1 },
      newest: { createdAt: -1 },
    };
    const defaultSort = upcoming === 'true' ? sortOptions.release : sortOptions.newest;

    const games = await Game.find(filter).sort(sortOptions[sort] || defaultSort);
    res.json(games);
  } catch (error) {
    handleError(res, error);
  }
};

// getting a single game by ID
exports.getGameById = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid game id' });
    }
    const game = await Game.findById(req.params.id);
    if (!game) return res.status(404).json({ message: 'Game not found' });
    res.json(game);
  } catch (error) {
    handleError(res, error);
  }
};

// Uploading new game - admin function
exports.createGame = async (req, res) => {
  try {
    const data = pickGameFields(req.body);
    const urlError = checkUrls(data);
    if (urlError) return res.status(400).json({ message: urlError });

    const game = await Game.create(data);
    res.status(201).json(game);
  } catch (error) {
    handleError(res, error);
  }
};

// Upadting a singlegame using id(admin function)
exports.updateGame = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid game id' });
    }
    const data = pickGameFields(req.body);
    const urlError = checkUrls(data);
    if (urlError) return res.status(400).json({ message: urlError });

    // validating new inputs
    const game = await Game.findByIdAndUpdate(req.params.id, data, {
      new: true,
      runValidators: true,
    });
    if (!game) return res.status(404).json({ message: 'Game not found' });
    res.json(game);
  } catch (error) {
    handleError(res, error);
  }
};

// Delete game with id - admin function
exports.deleteGame = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid game id' });
    }
    const game = await Game.findByIdAndDelete(req.params.id);
    if (!game) return res.status(404).json({ message: 'Game not found' });

    // Removing game from customer list as well
    await User.updateMany({}, { $pull: { wishlist: game._id } });

    res.json({ message: 'Game deleted' });
  } catch (error) {
    handleError(res, error);
  }
};