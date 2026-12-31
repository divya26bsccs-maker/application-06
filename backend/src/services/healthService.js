const env = require('../config/env');

function getHealthStatus() {
  return {
    status: 'ok',
    service: 'budget-heaven-backend',
    environment: env.nodeEnv,
    uptimeSeconds: Math.round(process.uptime()),
    timestamp: new Date().toISOString(),
  };
}

module.exports = { getHealthStatus };
