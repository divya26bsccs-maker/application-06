const {
  listIncome,
  createIncome,
  updateIncome,
  deleteIncome,
} = require('../services/incomeService');

async function list(req, res, next) {
  try {
    const items = await listIncome(req.user.householdId);
    res.status(200).json({ success: true, data: items });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const item = await createIncome({
      householdId: req.user.householdId,
      userId: req.user.id,
      payload: req.body || {},
    });
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function update(req, res, next) {
  try {
    const item = await updateIncome({
      householdId: req.user.householdId,
      id: req.params.id,
      payload: req.body || {},
    });
    res.status(200).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const result = await deleteIncome({
      householdId: req.user.householdId,
      id: req.params.id,
    });
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

module.exports = { list, create, update, remove };
