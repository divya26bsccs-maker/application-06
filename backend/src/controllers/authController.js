const { registerUser, loginUser, getUserById } = require('../services/authService');

async function register(req, res, next) {
  try {
    const data = await registerUser(req.body || {});
    res.status(201).json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function login(req, res, next) {
  try {
    const data = await loginUser(req.body || {});
    res.status(200).json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

function logout(req, res) {
  res.status(200).json({
    success: true,
    message: 'Logged out successfully',
  });
}

async function me(req, res, next) {
  try {
    const user = await getUserById(req.user.id);
    res.status(200).json({ success: true, data: { user } });
  } catch (err) {
    next(err);
  }
}

module.exports = { register, login, logout, me };
