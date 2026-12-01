
// Starting point of the backend
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');

const app = express();

// This will allow requests from the mobile app
app.use(cors());

 // This will allow the server to read JSON request bodies
app.use(express.json());

// Authentication routes (register, login, user profile)
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/games', require('./routes/gameRoutes'));
app.use('/api/news', require('./routes/newsRoutes'));
app.use('/api/wishlist', require('./routes/wishlistRoutes'));

// Make sure that  route to confirm the API is running
app.get('/', (req, res) => {
  res.json({ message: 'GameVault API is running' });
});

const PORT = process.env.PORT || 5000;

// First step : Connect to the database, then start the server.
// '0.0.0.0' lets mobile device phone reach the server over Wi-Fi.
connectDB().then(() => {
  app.listen(PORT, '0.0.0.0', () => console.log(`Server running on port ${PORT}`));
});