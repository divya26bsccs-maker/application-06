const {
  listBills,
  createBill,
  updateBillStatus,
  deleteBill,
} = require('../services/billService');

async function list(req, res, next) {
  try {
    const bills = await listBills(req.user.householdId);
    res.status(200).json({ success: true, data: bills });
  } catch (err) {
    next(err);
  }
}

async function create(req, res, next) {
  try {
    const bill = await createBill({
      householdId: req.user.householdId,
      payload: req.body || {},
    });
    res.status(201).json({ success: true, data: bill });
  } catch (err) {
    next(err);
  }
}

async function updateStatus(req, res, next) {
  try {
    const bill = await updateBillStatus({
      householdId: req.user.householdId,
      id: req.params.id,
      status: req.body?.status,
    });
    res.status(200).json({ success: true, data: bill });
  } catch (err) {
    next(err);
  }
}

async function remove(req, res, next) {
  try {
    const result = await deleteBill({
      householdId: req.user.householdId,
      id: req.params.id,
    });
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

module.exports = { list, create, updateStatus, remove };
