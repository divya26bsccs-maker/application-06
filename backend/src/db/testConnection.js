const { pool, testConnection } = require('../config/database');

testConnection()
  .then((row) => {
    console.log('PostgreSQL connection successful:', row);
    return pool.end();
  })
  .catch((err) => {
    console.error('PostgreSQL connection failed:', err.message);
    pool.end().finally(() => process.exit(1));
  });
