//  Model of individual games attributes
const mongoose = require('mongoose');

const gameSchema = new mongoose.Schema(
  {
    title: { type: String, required: true, trim: true },
    description: { type: String, required: true },
    genre: { type: String, required: true },
    platform: { type: String, default: 'PS5' },
    price: { type: Number, default: 0, min: 0 },
    rating: { type: Number, default: 0, min: 0, max: 10 },
    releaseDate: { type: Date },
    coverImage: { type: String, required: true },
    purchaseUrl: { type: String, default: '' },
    isUpcoming: { type: Boolean, default: false },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Game', gameSchema);