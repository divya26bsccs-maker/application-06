const express = require('express');
const healthRoutes = require('./healthRoutes');
const authRoutes = require('./authRoutes');
const householdRoutes = require('./householdRoutes');
const invitationRoutes = require('./invitationRoutes');
const incomeRoutes = require('./incomeRoutes');
const categoryRoutes = require('./categoryRoutes');
const billRoutes = require('./billRoutes');
const groceryRoutes = require('./groceryRoutes');
const schoolFeeRoutes = require('./schoolFeeRoutes');

const router = express.Router();

router.use('/health', healthRoutes);
router.use('/auth', authRoutes);
router.use('/household', householdRoutes);
router.use('/invitations', invitationRoutes);
router.use('/income', incomeRoutes);
router.use('/categories', categoryRoutes);
router.use('/bills', billRoutes);
router.use('/groceries', groceryRoutes);
router.use('/school-fees', schoolFeeRoutes);

module.exports = router;
