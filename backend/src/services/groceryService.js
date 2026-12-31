const { pool } = require('../config/database');

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatGrocery(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    itemName: row.item_name,
    quantity: Number(row.quantity),
    unitPrice: Number(row.unit_price),
    totalCost: Number(row.total_cost),
    store: row.store || '',
    purchaseDate: row.purchase_date,
    isShoppingList: Boolean(row.is_shopping_list),
    purchased: Boolean(row.purchased),
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function listGroceries(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const [itemsRes, catRes] = await Promise.all([
    pool.query(
      `SELECT * FROM grocery_items WHERE household_id = $1 ORDER BY purchase_date DESC, id DESC`,
      [householdId]
    ),
    pool.query(
      `SELECT budget_limit FROM categories WHERE household_id = $1 AND LOWER(name) = 'groceries' LIMIT 1`,
      [householdId]
    ),
  ]);

  const items = itemsRes.rows.map(formatGrocery);
  const monthlyLimit = catRes.rowCount > 0 ? Number(catRes.rows[0].budget_limit) : 8000;
  const totalSpent = items
    .filter((i) => i.purchased)
    .reduce((sum, i) => sum + i.totalCost, 0);

  return {
    items,
    summary: {
      monthlyLimit,
      totalSpent,
      remainingBudget: monthlyLimit - totalSpent,
    },
  };
}

async function createGrocery({ householdId, payload }) {
  const itemName = (payload.itemName || '').trim();
  const quantity = Number(payload.quantity ?? 1);
  const unitPrice = Number(payload.unitPrice ?? 0);
  const store = (payload.store || '').trim();
  const purchaseDate = payload.purchaseDate || new Date().toISOString().slice(0, 10);
  const isShoppingList = Boolean(payload.isShoppingList);
  const purchased = isShoppingList ? Boolean(payload.purchased) : true;

  if (!itemName) throw createHttpError('Item name is required', 400);
  if (Number.isNaN(quantity) || quantity <= 0) {
    throw createHttpError('Quantity must be greater than 0', 400);
  }
  if (Number.isNaN(unitPrice) || unitPrice < 0) {
    throw createHttpError('Unit price must be non-negative', 400);
  }

  const totalCost = Number((quantity * unitPrice).toFixed(2));

  const result = await pool.query(
    `INSERT INTO grocery_items (household_id, item_name, quantity, unit_price, total_cost, store, purchase_date, is_shopping_list, purchased)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
     RETURNING *`,
    [householdId, itemName, quantity, unitPrice, totalCost, store, purchaseDate, isShoppingList, purchased]
  );
  return formatGrocery(result.rows[0]);
}

async function togglePurchased({ householdId, id, purchased }) {
  const result = await pool.query(
    `UPDATE grocery_items
     SET purchased = $1, updated_at = NOW()
     WHERE id = $2 AND household_id = $3
     RETURNING *`,
    [Boolean(purchased), Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('Grocery item not found', 404);
  return formatGrocery(result.rows[0]);
}

async function deleteGrocery({ householdId, id }) {
  const result = await pool.query(
    `DELETE FROM grocery_items WHERE id = $1 AND household_id = $2 RETURNING id`,
    [Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('Grocery item not found', 404);
  return { deletedId: result.rows[0].id };
}

module.exports = { listGroceries, createGrocery, togglePurchased, deleteGrocery };
