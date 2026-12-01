
// CRUD operations for game news and articles
const mongoose = require('mongoose');
const News = require('../models/News');
const handleError = require('../utils/handleError');

// Only following fields may be set from the request body
const NEWS_FIELDS = ['title', 'content', 'imageUrl'];

const pickNewsFields = (body) => {
  const data = {};
  NEWS_FIELDS.forEach((field) => {
    if (body[field] !== undefined) data[field] = body[field];
  });
  return data;
};

// The image is optional. but if iamge was given, the link must me url
const checkImageUrl = (data) =>
  data.imageUrl && !/^https?:\/\/\S+$/i.test(data.imageUrl)
    ? 'imageUrl must be a valid link starting with http:// or https://'
    : null;

// GET method for News
exports.getNews = async (req, res) => {
  try {
    const news = await News.find().sort({ createdAt: -1 });
    res.json(news);
  } catch (error) {
    handleError(res, error);
  }
};

// Getting a single news using id
exports.getNewsById = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid news id' });
    }
    const article = await News.findById(req.params.id);
    if (!article) return res.status(404).json({ message: 'News not found' });
    res.json(article);
  } catch (error) {
    handleError(res, error);
  }
};

// Posting new news - admin function
exports.createNews = async (req, res) => {
  try {
    const data = pickNewsFields(req.body);
    const urlError = checkImageUrl(data);
    if (urlError) return res.status(400).json({ message: urlError });

    const article = await News.create(data);
    res.status(201).json(article);
  } catch (error) {
    handleError(res, error);
  }
};
// Update news with id - admin function
exports.updateNews = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid news id' });
    }
    const data = pickNewsFields(req.body);
    const urlError = checkImageUrl(data);
    if (urlError) return res.status(400).json({ message: urlError });

    const article = await News.findByIdAndUpdate(req.params.id, data, {
      new: true,
      runValidators: true,
    });
    if (!article) return res.status(404).json({ message: 'News not found' });
    res.json(article);
  } catch (error) {
    handleError(res, error);
  }
};

// DELETE news with id - admin function
exports.deleteNews = async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid news id' });
    }
    const article = await News.findByIdAndDelete(req.params.id);
    if (!article) return res.status(404).json({ message: 'News not found' });
    res.json({ message: 'News deleted' });
  } catch (error) {
    handleError(res, error);
  }
};