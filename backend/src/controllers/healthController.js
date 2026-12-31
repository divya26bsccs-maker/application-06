const { getHealthStatus } = require('../services/healthService');

function checkHealth(req, res) {
  res.status(200).json({
    success: true,
    data: getHealthStatus(),
  });
}

module.exports = { checkHealth };
