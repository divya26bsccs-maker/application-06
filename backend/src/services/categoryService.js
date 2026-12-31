const { pool } = require('../config/database');

const DEFAULT_EXPENSE_CATEGORIES = [
  { name: 'Groceries', icon: 'shopping_cart', color: '#4CAF50', budgetLimit: 8000 },
  { name: 'Electricity', icon: 'bolt', color: '#FFC107', budgetLimit: 2500 },
  { name: 'Water', icon: 'water_drop', color: '#2196F3', budgetLimit: 800 },
  { name: 'Rent', icon: 'home', color: '#6B21A8', budgetLimit: 15000 },
  { name: 'Transport', icon: 'directions_car', color: '#FF9800', budgetLimit: 4000 },
  { name: 'Medical', icon: 'local_hospital', color: '#E91E63', budgetLimit: 3000 },
  { name: 'Education', icon: 'school', color: '#3F51B5', budgetLimit: 5000 },
  { name: 'Entertainment', icon: 'movie', color: '#9C27B0', budgetLimit: 2000 },
];

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatCategory(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    name: row.name,
    type: row.type,
    icon: row.icon || 'category',
    color: row.color || '#6B21A8',
    budgetLimit: Number(row.budget_limit),
    metadata: row.metadata || {},
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function seedDefaultCategories(householdId) {
  for (const cat of DEFAULT_EXPENSE_CATEGORIES) {
    await pool.query(
      `INSERT INTO categories (household_id, name, type, icon, color, budget_limit)
       VALUES ($1, $2, 'expense', $3, $4, $5)`,
      [householdId, cat.name, cat.icon, cat.color, cat.budgetLimit]
    );
  }
}

async function listCategories(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  let result = await pool.query(
    `SELECT id, household_id, name, type, icon, color, budget_limit, metadata, created_at, updated_at
     FROM categories
     WHERE household_id = $1 AND type = 'expense'
     ORDER BY id ASC`,
    [householdId]
  );

  if (result.rowCount === 0) {
    await seedDefaultCategories(householdId);
    result = await pool.query(
      `SELECT id, household_id, name, type, icon, color, budget_limit, metadata, created_at, updated_at
       FROM categories
       WHERE household_id = $1 AND type = 'expense'
       ORDER BY id ASC`,
      [householdId]
    );
  }

  return result.rows.map(formatCategory);
}

async function createCategory({ householdId, payload }) {
  const name = (payload.name || '').trim();
  const icon = (payload.icon || 'category').trim();
  const color = (payload.color || '#6B21A8').trim();
  const budgetLimit = Number(payload.budgetLimit ?? 0);
  const metadata = typeof payload.metadata === 'object' && payload.metadata !== null
    ? payload.metadata
    : {};

  if (!name || name.length < 2) {
    throw createHttpError('Category name must be at least 2 characters', 400);
  }
  if (Number.isNaN(budgetLimit) || budgetLimit < 0) {
    throw createHttpError('Budget limit must be a non-negative number', 400);
  }

  const result = await pool.query(
    `INSERT INTO categories (household_id, name, type, icon, color, budget_limit, metadata)
     VALUES ($1, $2, 'expense', $3, $4, $5, $6)
     RETURNING id, household_id, name, type, icon, color, budget_limit, metadata, created_at, updated_at`,
    [householdId, name, icon, color, budgetLimit, JSON.stringify(metadata)]
  );

  return formatCategory(result.rows[0]);
}

async function updateCategory({ householdId, id, payload }) {
  const name = (payload.name || '').trim();
  const icon = (payload.icon || 'category').trim();
  const color = (payload.color || '#6B21A8').trim();
  const budgetLimit = Number(payload.budgetLimit ?? 0);
  const metadata = typeof payload.metadata === 'object' && payload.metadata !== null
    ? payload.metadata
    : {};

  if (!name || name.length < 2) {
    throw createHttpError('Category name must be at least 2 characters', 400);
  }
  if (Number.isNaN(budgetLimit) || budgetLimit < 0) {
    throw createHttpError('Budget limit must be a non-negative number', 400);
  }

  const result = await pool.query(
    `UPDATE categories
     SET name = $1,
         icon = $2,
         color = $3,
         budget_limit = $4,
         metadata = $5,
         updated_at = NOW()
     WHERE id = $6 AND household_id = $7
     RETURNING id, household_id, name, type, icon, color, budget_limit, metadata, created_at, updated_at`,
    [name, icon, color, budgetLimit, JSON.stringify(metadata), Number(id), householdId]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Category not found', 404);
  }

  return formatCategory(result.rows[0]);
}

async function deleteCategory({ householdId, id }) {
  const result = await pool.query(
    `DELETE FROM categories WHERE id = $1 AND household_id = $2 RETURNING id`,
    [Number(id), householdId]
  );

  if (result.rowCount === 0) {
    throw createHttpError('Category not found', 404);
  }

  return { deletedId: result.rows[0].id };
}

module.exports = { listCategories, createCategory, updateCategory, deleteCategory };
