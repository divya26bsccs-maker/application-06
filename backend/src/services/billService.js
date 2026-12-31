const { pool } = require('../config/database');

const ALLOWED_TYPES = ['rent', 'eb', 'water', 'internet', 'mobile', 'subscription', 'other'];
const ALLOWED_STATUSES = ['pending', 'paid', 'overdue'];
const ALLOWED_FREQUENCIES = ['monthly', 'quarterly', 'yearly'];

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatBill(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    name: row.name,
    billType: row.bill_type,
    amount: Number(row.amount),
    dueDay: row.due_day,
    frequency: row.frequency,
    status: row.status,
    reminderEnabled: Boolean(row.reminder_enabled),
    lastPaidAt: row.last_paid_at,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function listBills(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }
  const result = await pool.query(
    `SELECT * FROM fixed_bills WHERE household_id = $1 ORDER BY due_day ASC, id ASC`,
    [householdId]
  );
  return result.rows.map(formatBill);
}

async function createBill({ householdId, payload }) {
  const name = (payload.name || '').trim();
  const billType = (payload.billType || 'other').trim().toLowerCase();
  const amount = Number(payload.amount);
  const dueDay = Number(payload.dueDay);
  const frequency = (payload.frequency || 'monthly').trim().toLowerCase();
  const reminderEnabled = payload.reminderEnabled !== false;

  if (!name) throw createHttpError('Bill name is required', 400);
  if (!ALLOWED_TYPES.includes(billType)) {
    throw createHttpError(`billType must be one of: ${ALLOWED_TYPES.join(', ')}`, 400);
  }
  if (Number.isNaN(amount) || amount < 0) {
    throw createHttpError('Amount must be a non-negative number', 400);
  }
  if (!Number.isInteger(dueDay) || dueDay < 1 || dueDay > 31) {
    throw createHttpError('Due day must be between 1 and 31', 400);
  }
  if (!ALLOWED_FREQUENCIES.includes(frequency)) {
    throw createHttpError(`frequency must be one of: ${ALLOWED_FREQUENCIES.join(', ')}`, 400);
  }

  const result = await pool.query(
    `INSERT INTO fixed_bills (household_id, name, bill_type, amount, due_day, frequency, reminder_enabled)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING *`,
    [householdId, name, billType, amount, dueDay, frequency, reminderEnabled]
  );
  return formatBill(result.rows[0]);
}

async function updateBillStatus({ householdId, id, status }) {
  const normalizedStatus = (status || '').trim().toLowerCase();
  if (!ALLOWED_STATUSES.includes(normalizedStatus)) {
    throw createHttpError(`status must be one of: ${ALLOWED_STATUSES.join(', ')}`, 400);
  }

  const result = await pool.query(
    `UPDATE fixed_bills
     SET status = $1,
         last_paid_at = CASE WHEN $1 = 'paid' THEN NOW() ELSE last_paid_at END,
         updated_at = NOW()
     WHERE id = $2 AND household_id = $3
     RETURNING *`,
    [normalizedStatus, Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('Bill not found', 404);
  return formatBill(result.rows[0]);
}

async function deleteBill({ householdId, id }) {
  const result = await pool.query(
    `DELETE FROM fixed_bills WHERE id = $1 AND household_id = $2 RETURNING id`,
    [Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('Bill not found', 404);
  return { deletedId: result.rows[0].id };
}

module.exports = { listBills, createBill, updateBillStatus, deleteBill };
