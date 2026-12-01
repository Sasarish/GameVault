// dummy admin account
require('dotenv').config();
const mongoose = require('mongoose');
const User = require('../models/User');

const seedAdmin = async () => {
  try {
    await mongoose.connect(process.env.MONGO_URI);

    //Only run first time, if the admin already exists this will not run
    const existing = await User.findOne({ username: 'admin' });
    if (existing) {
      console.log('Admin already exists');
    } else {
      //Creating admin account for testing
      await User.create({
        username: 'admin',
        email: 'admin@gamevault.com',
        password: 'admin123',
        role: 'admin',
      });
      console.log('Admin account created');
    }
  } catch (error) {
    console.error('Seeding failed:', error.message);
  } finally {
    await mongoose.disconnect();
  }
};

seedAdmin();