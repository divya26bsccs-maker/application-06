const express = require('express');
const { create, list, accept } = require('../controllers/invitationController');
const { requireAuth } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth);
router.get('/', list);
router.post('/', create);
router.post('/accept', accept);

module.exports = router;
