const { pool } = require('../config/database');

const ALLOWED_FEE_TYPES = ['tuition', 'books', 'uniform', 'transport', 'exam', 'other'];
const ALLOWED_STATUSES = ['pending', 'paid', 'overdue'];

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatSchoolFee(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    childName: row.child_name,
    feeType: row.fee_type,
    term: row.term,
    academicYear: row.academic_year,
    amount: Number(row.amount),
    dueDate: row.due_date,
    status: row.status,
    paidAt: row.paid_at,
    notes: row.notes || '',
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function listSchoolFees({ householdId, academicYear }) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  let query = `SELECT * FROM school_fees WHERE household_id = $1`;
  const params = [householdId];

  if (academicYear && academicYear.trim()) {
    params.push(academicYear.trim());
    query += ` AND academic_year = $${params.length}`;
  }

  query += ` ORDER BY academic_year DESC, due_date ASC, id ASC`;

  const result = await pool.query(query, params);
  const items = result.rows.map(formatSchoolFee);

  const totalFees = items.reduce((sum, item) => sum + item.amount, 0);
  const totalPaid = items
    .filter((item) => item.status === 'paid')
    .reduce((sum, item) => sum + item.amount, 0);

  return {
    items,
    summary: {
      totalFees,
      totalPaid,
      totalPending: totalFees - totalPaid,
    },
  };
}

async function createSchoolFee({ householdId, payload }) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const childName = (payload.childName || '').trim();
  const feeType = (payload.feeType || 'tuition').trim().toLowerCase();
  const term = (payload.term || 'term_1').trim();
  const academicYear = (payload.academicYear || '').trim();
  const amount = Number(payload.amount);
  const dueDate = payload.dueDate || new Date().toISOString().slice(0, 10);
  const notes = (payload.notes || '').trim();

  if (!childName) throw createHttpError('Child name is required', 400);
  if (!ALLOWED_FEE_TYPES.includes(feeType)) {
    throw createHttpError(`feeType must be one of: ${ALLOWED_FEE_TYPES.join(', ')}`, 400);
  }
  if (!term) throw createHttpError('Term is required', 400);
  if (!academicYear) throw createHttpError('Academic year is required', 400);
  if (Number.isNaN(amount) || amount < 0) {
    throw createHttpError('Amount must be a non-negative number', 400);
  }

  const result = await pool.query(
    `INSERT INTO school_fees (household_id, child_name, fee_type, term, academic_year, amount, due_date, notes)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
     RETURNING *`,
    [householdId, childName, feeType, term, academicYear, amount, dueDate, notes]
  );
  return formatSchoolFee(result.rows[0]);
}

async function updateSchoolFeeStatus({ householdId, id, status }) {
  const normalizedStatus = (status || '').trim().toLowerCase();
  if (!ALLOWED_STATUSES.includes(normalizedStatus)) {
    throw createHttpError(`status must be one of: ${ALLOWED_STATUSES.join(', ')}`, 400);
  }

  const result = await pool.query(
    `UPDATE school_fees
     SET status = $1,
         paid_at = CASE WHEN $1 = 'paid' THEN NOW() ELSE paid_at END,
         updated_at = NOW()
     WHERE id = $2 AND household_id = $3
     RETURNING *`,
    [normalizedStatus, Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('School fee record not found', 404);
  return formatSchoolFee(result.rows[0]);
}

async function deleteSchoolFee({ householdId, id }) {
  const result = await pool.query(
    `DELETE FROM school_fees WHERE id = $1 AND household_id = $2 RETURNING id`,
    [Number(id), householdId]
  );
  if (result.rowCount === 0) throw createHttpError('School fee record not found', 404);
  return { deletedId: result.rows[0].id };
}

module.exports = { listSchoolFees, createSchoolFee, updateSchoolFeeStatus, deleteSchoolFee };
