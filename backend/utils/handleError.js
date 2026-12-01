// This function turn the all errors into clean JSON responses.
module.exports = (res, error) => {
  // Mongoose validation errors
  if (error.name === 'ValidationError') {
    const messages = Object.values(error.errors).map((e) => e.message);
    return res.status(400).json({ message: messages.join(', ') });
  }
  // Other all errors
  res.status(500).json({ message: 'Server error', error: error.message });
};