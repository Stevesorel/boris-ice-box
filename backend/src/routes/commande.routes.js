const router = require('express').Router();
const auth = require('../middlewares/auth');
const { validateCommande } = require('../middlewares/validate');
const c = require('../controllers/commande.controller');
router.get('/',                auth, c.getAll);
router.get('/:id',             auth, c.getOne);
router.post('/',      validateCommande,  c.create);
router.patch('/:id/statut', auth, c.updateStatut);
router.delete('/:id', auth, c.remove);
// Dans commande.routes.js
router.get('/export/excel', auth, c.exportExcel);
router.get('/export/pdf', auth, c.exportPdf);
module.exports = router;
