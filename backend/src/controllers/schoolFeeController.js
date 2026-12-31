const {
  listSchoolFees,
  createSchoolFee,
  updateSchoolFeeStatus,
  deleteSchoolFee,
} = require('../services/schoolFeeService');

async function list(req, res, next) {
  try {
    const data = await listSchoolFees({
      householdId: req.user.householdId,
      academicYear: req.query?.academicYear,
    });
    res.status(200).json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const item = await createSchoolFee({
      householdId: req.user.householdId,
      payload: req.body || {},
    });
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function updateStatus(req, res, next) {
  try {
    const item = await updateSchoolFeeStatus({
      householdId: req.user.householdId,
      id: req.params.id,
      status: req.body?.status,
    });
    res.status(200).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const result = await deleteSchoolFee({
      householdId: req.user.householdId,
      id: req.params.id,
    });
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

module.exports = { list, create, updateStatus, remove };
