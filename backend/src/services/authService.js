const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../config/database');
const env = require('../config/env');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function signToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email,
      householdId: user.household_id,
    },
    env.jwt.secret,
    { expiresIn: env.jwt.expiresIn }
  );
}

function sanitizeUser(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    name: row.name,
    email: row.email,
    role: row.role,
    createdAt: row.created_at,
  };
}

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

async function registerUser({ name, email, password }) {
  const trimmedName = (name || '').trim();
  const normalizedEmail = (email || '').trim().toLowerCase();

  if (!trimmedName || trimmedName.length < 2) {
    throw createHttpError('Name must be at least 2 characters', 400);
  }
  if (!EMAIL_REGEX.test(normalizedEmail)) {
    throw createHttpError('Please provide a valid email address', 400);
  }
  if (!password || String(password).length < 6) {
    throw createHttpError('Password must be at least 6 characters', 400);
  }

  const existing = await pool.query('SELECT id FROM users WHERE email = $1', [normalizedEmail]);
  if (existing.rowCount > 0) {
    throw createHttpError('An account with this email already exists', 409);
  }

  const passwordHash = await bcrypt.hash(String(password), 10);

  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const householdRes = await client.query(
      'INSERT INTO households (name) VALUES ($1) RETURNING id',
      [`${trimmedName}'s Household`]
    );
    const householdId = householdRes.rows[0].id;

    const userRes = await client.query(
      `INSERT INTO users (household_id, name, email, password_hash, role)
       VALUES ($1, $2, $3, $4, 'owner')
       RETURNING id, household_id, name, email, role, created_at`,
      [householdId, trimmedName, normalizedEmail, passwordHash]
    );
    await client.query('COMMIT');

    const userRow = userRes.rows[0];
    return { token: signToken(userRow), user: sanitizeUser(userRow) };
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}

async function loginUser({ email, password }) {
  const normalizedEmail = (email || '').trim().toLowerCase();
  if (!EMAIL_REGEX.test(normalizedEmail) || !password) {
    throw createHttpError('Valid email and password are required', 400);
  }

  const result = await pool.query(
    `SELECT id, household_id, name, email, password_hash, role, created_at
     FROM users
     WHERE email = $1`,
    [normalizedEmail]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Invalid email or password', 401);
  }

  const userRow = result.rows[0];
  const valid = await bcrypt.compare(String(password), userRow.password_hash);
  if (!valid) {
    throw createHttpError('Invalid email or password', 401);
  }

  return { token: signToken(userRow), user: sanitizeUser(userRow) };
}

async function getUserById(userId) {
  const result = await pool.query(
    `SELECT id, household_id, name, email, role, created_at
     FROM users
     WHERE id = $1`,
    [userId]
  );
  if (result.rowCount === 0) {
    throw createHttpError('User not found', 404);
  }
  return sanitizeUser(result.rows[0]);
}

module.exports = { registerUser, loginUser, getUserById };
