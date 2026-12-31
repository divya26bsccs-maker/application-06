const { Pool } = require('pg');
const env = require('./env');

const pool = new Pool({
  host: env.db.host,
  port: env.db.port,
  database: env.db.database,
  user: env.db.user,
  password: env.db.password,
  ssl: env.db.ssl ? { rejectUnauthorized: false } : false,
});

async function testConnection() {
  const result = await pool.query('SELECT NOW() AS current_time, current_database() AS database');
  return result.rows[0];
}

module.exports = { pool, testConnection };
