const express = require('express');
const { list, create, updatePurchased, remove } = require('../controllers/groceryController');
const { requireAuth } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(requireAuth);
router.get('/', list);
router.post('/', create);
router.patch('/:id/purchased', updatePurchased);
router.delete('/:id', remove);

module.exports = router;
