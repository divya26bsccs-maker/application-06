const { pool } = require('../config/database');

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatHousehold(row) {
  return {
    id: row.id,
    name: row.name,
    currency: row.currency,
    membersCount: row.members_count,
    monthlyIncome: Number(row.monthly_income),
    preferences: row.preferences || {},
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function getHouseholdProfile(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const [householdRes, membersRes] = await Promise.all([
    pool.query(
      `SELECT id, name, currency, members_count, monthly_income, preferences, created_at, updated_at
       FROM households
       WHERE id = $1`,
      [householdId]
    ),
    pool.query(
      `SELECT id, name, email, role
       FROM users
       WHERE household_id = $1
       ORDER BY id ASC`,
      [householdId]
    ),
  ]);

  if (householdRes.rowCount === 0) {
    throw createHttpError('Household not found', 404);
  }

  return {
    ...formatHousehold(householdRes.rows[0]),
    members: membersRes.rows,
  };
}

async function updateHouseholdProfile(householdId, payload) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const name = (payload.name || '').trim();
  const currency = (payload.currency || 'INR').trim().toUpperCase();
  const membersCount = Number(payload.membersCount);
  const monthlyIncome = Number(payload.monthlyIncome);
  const preferences = typeof payload.preferences === 'object' && payload.preferences !== null
    ? payload.preferences
    : {};

  if (!name || name.length < 2) {
    throw createHttpError('Family name must be at least 2 characters', 400);
  }
  if (!Number.isInteger(membersCount) || membersCount < 1) {
    throw createHttpError('Members count must be at least 1', 400);
  }
  if (Number.isNaN(monthlyIncome) || monthlyIncome < 0) {
    throw createHttpError('Monthly income must be a non-negative number', 400);
  }

  const result = await pool.query(
    `UPDATE households
     SET name = $1,
         currency = $2,
         members_count = $3,
         monthly_income = $4,
         preferences = $5,
         updated_at = NOW()
     WHERE id = $6
     RETURNING id, name, currency, members_count, monthly_income, preferences, created_at, updated_at`,
    [name, currency, membersCount, monthlyIncome, JSON.stringify(preferences), householdId]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Household not found', 404);
  }

  return formatHousehold(result.rows[0]);
}

module.exports = { getHouseholdProfile, updateHouseholdProfile };
