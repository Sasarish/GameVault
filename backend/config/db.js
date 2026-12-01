// This file Connects the Node.js server to MongoDB Atlas using Mongoose
const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    //Getting url from .env file
    await mongoose.connect(process.env.MONGO_URI);
    console.log('MongoDB connected');
  } catch (error) {
    console.error('MongoDB connection failed:', error.message);
    //Stop the server if the database not connected or not reachable
    process.exit(1);
  }
};

module.exports = connectDB;