const {
  listGroceries,
  createGrocery,
  togglePurchased,
  deleteGrocery,
} = require('../services/groceryService');

async function list(req, res, next) {
  try {
    const data = await listGroceries(req.user.householdId);
    res.status(200).json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const item = await createGrocery({
      householdId: req.user.householdId,
      payload: req.body || {},
    });
    res.status(201).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function updatePurchased(req, res, next) {
  try {
    const item = await togglePurchased({
      householdId: req.user.householdId,
      id: req.params.id,
      purchased: req.body?.purchased,
    });
    res.status(200).json({ success: true, data: item });
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const result = await deleteGrocery({
      householdId: req.user.householdId,
      id: req.params.id,
    });
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

module.exports = { list, create, updatePurchased, remove };
