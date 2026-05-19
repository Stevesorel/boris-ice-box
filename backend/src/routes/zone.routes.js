const router = require('express').Router();
const auth = require('../middlewares/auth');
const { validateZone } = require('../middlewares/validate');
const c = require('../controllers/zone.controller');
router.get('/',       c.getAll);
router.post('/',      auth, validateZone, c.create);
router.put('/:id',    auth, c.update);
router.delete('/:id', auth, c.remove);
module.exports = router;
