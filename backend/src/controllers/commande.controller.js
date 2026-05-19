const { Commande, CommandeDetail, Client, ZoneLivraison, Produit } = require('../models');

const genReference = async () => {
  const year  = new Date().getFullYear();
  const count = await Commande.count();
  return `BOX${year}${count + 1}`;
};

exports.getAll = async (req, res) => {
  try {
    const page   = parseInt(req.query.page)   || 1;
    const limit  = parseInt(req.query.limit)  || 10;
    const statut = req.query.statut           || null;
    const offset = (page - 1) * limit;

    const where = statut ? { statut } : {};

    const { count, rows } = await Commande.findAndCountAll({
      where,
      include: [
        { model: Client },
        { model: ZoneLivraison },
        { model: CommandeDetail, include: [{ model: Produit, attributes: ['id', 'nom'] }] }
      ],
      order:  [['createdAt', 'DESC']],
      limit,
      offset
    });

    res.json({
      commandes: rows,
      total:     count,
      page,
      pages:     Math.ceil(count / limit),
      limit
    });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.getOne = async (req, res) => {
  try {
    const commande = await Commande.findByPk(req.params.id, {
      include: [
        { model: Client },
        { model: ZoneLivraison },
        { model: CommandeDetail, include: [{ model: Produit }] }
      ]
    });
    if (!commande) return res.status(404).json({ message: 'Commande non trouvée' });
    res.json(commande);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.create = async (req, res) => {
  try {
    const { nom_client, telephone, email, adresse, zone_id, produits } = req.body;

    const zone = await ZoneLivraison.findByPk(zone_id);
    if (!zone) return res.status(404).json({ message: 'Zone non trouvée' });

    let total = parseFloat(zone.frais);
    const details = [];

    for (const item of produits) {
      const produit = await Produit.findByPk(item.produit_id);
      if (!produit) return res.status(404).json({ message: `Produit ${item.produit_id} non trouvé` });
      const prix_total = parseFloat(produit.prix_base) * item.quantite;
      total += prix_total;
      details.push({
        produit_id:    produit.id,
        nom_produit:   produit.nom,
        prix_unitaire: produit.prix_base,
        quantite:      item.quantite,
        prix_total
      });
    }

    let client = await Client.findOne({ where: { telephone } });
    if (!client) client = await Client.create({ nom: nom_client, telephone, email });

    const reference = await genReference();
    const commande  = await Commande.create({
      reference, client_id: client.id, zone_id,
      nom_client, telephone, email, adresse, total
    });

    for (const d of details) {
      await CommandeDetail.create({ ...d, commande_id: commande.id });
    }

    res.status(201).json({ ...commande.toJSON(), details });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.updateStatut = async (req, res) => {
  try {
    const commande = await Commande.findByPk(req.params.id);
    if (!commande) return res.status(404).json({ message: 'Commande non trouvée' });
    await commande.update({ statut: req.body.statut });
    res.json(commande);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};
