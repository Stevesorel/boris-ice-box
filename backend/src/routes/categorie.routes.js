const router = require('express').Router();
const auth = require('../middlewares/auth');
const { validateCategorie } = require('../middlewares/validate');
const c = require('../controllers/categorie.controller');
router.get('/',       c.getAll);
router.post('/',      auth, validateCategorie, c.create);
router.put('/:id',    auth, c.update);
router.delete('/:id', auth, c.remove);
module.exports = router;
