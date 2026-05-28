const router = require('express').Router();
const auth = require('../middlewares/auth');
const c = require('../controllers/whatsapp.controller');

router.post('/', c.create);
router.get('/', c.getAll);
router.get('/:id', c.getOne);
router.patch('/:id/statut', c.updateStatut);
router.delete('/:id', c.remove);

module.exports = router;