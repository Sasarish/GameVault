// This file will Handles registration, login and getting logged user details
const jwt = require('jsonwebtoken');
const User = require('../models/User');

// This function will create a signed token that stores the user's id and role.
// The app sends this created token with every protected request.
const generateToken = (user) =>
  jwt.sign({ id: user._id, role: user.role }, process.env.JWT_SECRET, {
    expiresIn: '7d',
  });

// Format the user data sent back to the app
const formatUser = (user) => ({
  id: user._id,
  username: user.username,
  email: user.email,
  role: user.role,
});


// Register new account
exports.register = async (req, res) => {
  try {
    const { username, email, password } = req.body;

    // Input validation
    if (![username, email, password].every((v) => typeof v === 'string' && v.trim())) {
      return res.status(400).json({ message: 'Username, email and password are required' });
    }
    if (!/^\S+@\S+\.\S+$/.test(email)) {
      return res.status(400).json({ message: 'Please enter a valid email address' });
    }
    if (password.length < 6) {
      return res.status(400).json({ message: 'Password must be at least 6 characters' });
    }

    // This function will prevent duplicate account register
    const exists = await User.findOne({
      $or: [{ username: username.trim() }, { email: email.toLowerCase().trim() }],
    });
    if (exists) {
      return res.status(409).json({ message: 'Username or email is already registered' });
    }

    // Default role is customer
    const user = await User.create({ username, email, password });

    res.status(201).json({ token: generateToken(user), user: formatUser(user) });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};


// user login
exports.login = async (req, res) => {
  try {
    const { identifier, password } = req.body;

    if (typeof identifier !== 'string' || typeof password !== 'string' || !identifier || !password) {
      return res.status(400).json({ message: 'Please enter your username/email and password' });
    }

    const user = await User.findOne({
      $or: [{ username: identifier.trim() }, { email: identifier.toLowerCase().trim() }],
    });


    if (!user || !(await user.matchPassword(password))) {
      return res.status(401).json({ message: 'Invalid username/email or password' });
    }

    res.json({ token: generateToken(user), user: formatUser(user) });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};


// User profile
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json({ user: formatUser(user) });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};