const router = require('express').Router();
const c = require('../controllers/chat.controller');

router.post('/', c.chat);

module.exports = router;