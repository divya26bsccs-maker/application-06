const {
  getHouseholdProfile,
  updateHouseholdProfile,
} = require('../services/householdService');

async function getProfile(req, res, next) {
  try {
    const profile = await getHouseholdProfile(req.user.householdId);
    res.status(200).json({ success: true, data: profile });
  } catch (err) {
    next(err);
  }
}

async function updateProfile(req, res, next) {
  try {
    const profile = await updateHouseholdProfile(req.user.householdId, req.body || {});
    res.status(200).json({ success: true, data: profile });
  } catch (err) {
    next(err);
  }
}

module.exports = { getProfile, updateProfile };
