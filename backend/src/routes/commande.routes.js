const router = require('express').Router();
const auth = require('../middlewares/auth');
const { validateCommande } = require('../middlewares/validate');
const c = require('../controllers/commande.controller');
router.get('/',                auth, c.getAll);
router.get('/:id',             auth, c.getOne);
router.post('/',      validateCommande,  c.create);
router.patch('/:id/statut', auth, c.updateStatut);
module.exports = router;
