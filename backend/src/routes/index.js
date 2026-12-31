const express = require('express');
const healthRoutes = require('./healthRoutes');
const authRoutes = require('./authRoutes');
const householdRoutes = require('./householdRoutes');
const invitationRoutes = require('./invitationRoutes');

const router = express.Router();

router.use('/health', healthRoutes);
router.use('/auth', authRoutes);
router.use('/household', householdRoutes);
router.use('/invitations', invitationRoutes);

module.exports = router;
