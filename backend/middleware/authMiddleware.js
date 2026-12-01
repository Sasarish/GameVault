const jwt = require('jsonwebtoken');


// It prevent from different user roles' accessing activities that belongs to other users'
exports.protect = (req, res, next) => {
  const header = req.headers.authorization;

  if (!header || !header.startsWith('Bearer ')) {
    return res.status(401).json({ message: 'Not logged in' });
  }

  try {
    const token = header.split(' ')[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = { id: decoded.id, role: decoded.role };
    // If the token is valid, continue to the route
    next();
  } catch (error) {
    res.status(401).json({ message: 'Session expired or invalid, please log in again' });
  }
};

// verifying user role = "admin"
exports.adminOnly = (req, res, next) => {
  if (req.user && req.user.role === 'admin') {
    return next();
  }
  res.status(403).json({ message: 'Access denied: admins only' });
};