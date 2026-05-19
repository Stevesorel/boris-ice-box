const { ZoneLivraison } = require('../models');

exports.getAll = async (req, res) => {
  try {
    res.json(await ZoneLivraison.findAll());
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};
exports.create = async (req, res) => {
  try {
    res.status(201).json(await ZoneLivraison.create(req.body));
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};
exports.update = async (req, res) => {
  try {
    const zone = await ZoneLivraison.findByPk(req.params.id);
    if (!zone) return res.status(404).json({ message: 'Zone non trouvée' });
    await zone.update(req.body);
    res.json(zone);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};
exports.remove = async (req, res) => {
  try {
    const zone = await ZoneLivraison.findByPk(req.params.id);
    if (!zone) return res.status(404).json({ message: 'Zone non trouvée' });
    await zone.destroy();
    res.json({ message: 'Zone supprimée' });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};
