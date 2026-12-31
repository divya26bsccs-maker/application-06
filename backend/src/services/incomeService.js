const { pool } = require('../config/database');

const ALLOWED_SOURCES = ['salary', 'business', 'rental', 'additional'];

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatIncome(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    userId: row.user_id,
    sourceType: row.source_type,
    amount: Number(row.amount),
    description: row.description || '',
    incomeDate: row.income_date,
    isRecurring: Boolean(row.is_recurring),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function validatePayload(payload) {
  const sourceType = (payload.sourceType || 'salary').trim().toLowerCase();
  const amount = Number(payload.amount);
  const description = (payload.description || '').trim();
  const incomeDate = payload.incomeDate || new Date().toISOString().slice(0, 10);
  const isRecurring = Boolean(payload.isRecurring);

  if (!ALLOWED_SOURCES.includes(sourceType)) {
    throw createHttpError(`sourceType must be one of: ${ALLOWED_SOURCES.join(', ')}`, 400);
  }
  if (Number.isNaN(amount) || amount <= 0) {
    throw createHttpError('Amount must be a positive number', 400);
  }

  return { sourceType, amount, description, incomeDate, isRecurring };
}

async function listIncome(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const result = await pool.query(
    `SELECT id, household_id, user_id, source_type, amount, description, income_date, is_recurring, created_at, updated_at
     FROM income
     WHERE household_id = $1
     ORDER BY income_date DESC, id DESC`,
    [householdId]
  );

  return result.rows.map(formatIncome);
}

async function createIncome({ householdId, userId, payload }) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }
  const { sourceType, amount, description, incomeDate, isRecurring } = validatePayload(payload);

  const result = await pool.query(
    `INSERT INTO income (household_id, user_id, source_type, amount, description, income_date, is_recurring)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING id, household_id, user_id, source_type, amount, description, income_date, is_recurring, created_at, updated_at`,
    [householdId, userId, sourceType, amount, description, incomeDate, isRecurring]
  );

  return formatIncome(result.rows[0]);
}

async function updateIncome({ householdId, id, payload }) {
  const { sourceType, amount, description, incomeDate, isRecurring } = validatePayload(payload);

  const result = await pool.query(
    `UPDATE income
     SET source_type = $1,
         amount = $2,
         description = $3,
         income_date = $4,
         is_recurring = $5,
         updated_at = NOW()
     WHERE id = $6 AND household_id = $7
     RETURNING id, household_id, user_id, source_type, amount, description, income_date, is_recurring, created_at, updated_at`,
    [sourceType, amount, description, incomeDate, isRecurring, Number(id), householdId]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Income entry not found', 404);
  }

  return formatIncome(result.rows[0]);
}

async function deleteIncome({ householdId, id }) {
  const result = await pool.query(
    `DELETE FROM income WHERE id = $1 AND household_id = $2 RETURNING id`,
    [Number(id), householdId]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Income entry not found', 404);
  }

  return { deletedId: result.rows[0].id };
}

module.exports = { listIncome, createIncome, updateIncome, deleteIncome };
