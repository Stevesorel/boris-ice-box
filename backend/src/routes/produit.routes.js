// const router  = require('express').Router();
// const auth    = require('../middlewares/auth');
// const upload  = require('../middlewares/upload');
// const { validateProduit } = require('../middlewares/validate');
// const c       = require('../controllers/produit.controller');
// router.get('/slug/:slug',                                         c.getBySlug);  // ← AJOUTER ICI (avant /:id)
// router.get('/',                                                    c.getAll);
// router.get('/:id',                                                 c.getOne);
// router.post('/',      auth, upload.array('images', 10), validateProduit, c.create);
// router.put('/:id',    auth,                                        c.update);
// router.delete('/:id', auth,                                        c.remove);
// router.post('/:id/images',           auth, upload.array('images', 10), c.addImages);
// router.delete('/:id/images/:imageId', auth,                        c.removeImage);
// module.exports = router;


const router  = require('express').Router();
const auth    = require('../middlewares/auth');
const { upload, compressImages } = require('../middlewares/upload');
const { validateProduit } = require('../middlewares/validate');
const c       = require('../controllers/produit.controller');

router.get('/slug/:slug', c.getBySlug);
router.get('/', c.getAll);
router.get('/:id', c.getOne);

// Création avec compression
router.post('/', auth, upload.array('images', 10), compressImages, validateProduit, c.create);

router.put('/:id', auth, c.update);
router.delete('/:id', auth, c.remove);

// Ajout d'images avec compression
router.post('/:id/images', auth, upload.array('images', 10), compressImages, c.addImages);

router.delete('/:id/images/:imageId', auth, c.removeImage);

module.exports = router;