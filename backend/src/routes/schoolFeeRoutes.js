const express = require('express');
const { list, create, updateStatus, remove } = require('../controllers/schoolFeeController');
const { requireAuth } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth);
router.get('/', list);
router.post('/', create);
router.patch('/:id/status', updateStatus);
router.delete('/:id', remove);

module.exports = router;
