const express = require('express');
const healthRoutes = require('./healthRoutes');
const authRoutes = require('./authRoutes');
const householdRoutes = require('./householdRoutes');
const invitationRoutes = require('./invitationRoutes');
const incomeRoutes = require('./incomeRoutes');

const router = express.Router();

router.use('/health', healthRoutes);
router.use('/auth', authRoutes);
router.use('/household', householdRoutes);
router.use('/invitations', invitationRoutes);
router.use('/income', incomeRoutes);

module.exports = router;
