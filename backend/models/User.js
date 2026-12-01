//User moder with attributes and function
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    username: { type: String, required: true, unique: true, trim: true },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    password: { type: String, required: true, minlength: 6 },

    // 2 roles admin and customer (default)
    role: { type: String, enum: ['customer', 'admin'], default: 'customer' },

    // wishlist: customer's personalized game preference
    wishlist: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Game' }],
  },
  { timestamps: true }
);

// This function will run before every save
userSchema.pre('save', async function () {
  if (!this.isModified('password')) return;
  this.password = await bcrypt.hash(this.password, 10);
});

//Login username and password check
userSchema.methods.matchPassword = function (enteredPassword) {
  return bcrypt.compare(enteredPassword, this.password);
};

module.exports = mongoose.model('User', userSchema);