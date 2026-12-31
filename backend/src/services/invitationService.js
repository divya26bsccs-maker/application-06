const crypto = require('crypto');
const { pool } = require('../config/database');

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const EXPIRY_HOURS = 48;

function createHttpError(message, statusCode) {
  const err = new Error(message);
  err.statusCode = statusCode;
  return err;
}

function formatInvitation(row) {
  return {
    id: row.id,
    householdId: row.household_id,
    invitedBy: row.invited_by,
    email: row.email,
    token: row.token,
    status: row.status,
    expiresAt: row.expires_at,
    acceptedAt: row.accepted_at,
    createdAt: row.created_at,
  };
}

async function createInvitation({ householdId, invitedBy, email }) {
  const normalizedEmail = (email || '').trim().toLowerCase();
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }
  if (!EMAIL_REGEX.test(normalizedEmail)) {
    throw createHttpError('Please provide a valid spouse email address', 400);
  }

  const token = crypto.randomBytes(32).toString('hex');
  const expiresAt = new Date(Date.now() + EXPIRY_HOURS * 60 * 60 * 1000);

  const result = await pool.query(
    `INSERT INTO invitations (household_id, invited_by, email, token, expires_at)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id, household_id, invited_by, email, token, status, expires_at, accepted_at, created_at`,
    [householdId, invitedBy, normalizedEmail, token, expiresAt]
  );

  return formatInvitation(result.rows[0]);
}

async function listInvitations(householdId) {
  if (!householdId) {
    throw createHttpError('No household associated with this account', 404);
  }

  const result = await pool.query(
    `SELECT id, household_id, invited_by, email, token, status, expires_at, accepted_at, created_at
     FROM invitations
     WHERE household_id = $1
     ORDER BY created_at DESC`,
    [householdId]
  );

  return result.rows.map(formatInvitation);
}

async function acceptInvitation({ token, userId }) {
  const trimmedToken = (token || '').trim();
  if (!trimmedToken) {
    throw createHttpError('Invitation token is required', 400);
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    const inviteRes = await client.query(
      `SELECT id, household_id, status, expires_at
       FROM invitations
       WHERE token = $1
       FOR UPDATE`,
      [trimmedToken]
    );

    if (inviteRes.rowCount === 0) {
      throw createHttpError('Invalid invitation token', 404);
    }

    const invite = inviteRes.rows[0];
    if (invite.status !== 'pending') {
      throw createHttpError(`Invitation is already ${invite.status}`, 400);
    }

    if (new Date(invite.expires_at) < new Date()) {
      await client.query(`UPDATE invitations SET status = 'expired' WHERE id = $1`, [invite.id]);
      await client.query('COMMIT');
      throw createHttpError('Invitation token has expired', 410);
    }

    await client.query(
      `UPDATE users
       SET household_id = $1, role = 'member', updated_at = NOW()
       WHERE id = $2`,
      [invite.household_id, userId]
    );

    await client.query(
      `UPDATE invitations
       SET status = 'accepted', accepted_by = $1, accepted_at = NOW()
       WHERE id = $2`,
      [userId, invite.id]
    );

    await client.query('COMMIT');

    return {
      householdId: invite.household_id,
      message: 'Successfully joined the shared household budget.',
    };
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}

module.exports = { createInvitation, listInvitations, acceptInvitation };
