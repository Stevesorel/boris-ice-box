const { WhatsappCommande } = require('../models');

// Générer une référence unique
const genReference = async () => {
  const date = new Date();
  const prefix = `WA${date.getFullYear()}${(date.getMonth()+1).toString().padStart(2,'0')}`;
  const count = await WhatsappCommande.count();
  return `${prefix}${(count + 1).toString().padStart(4, '0')}`;
};

exports.create = async (req, res) => {
  try {
    const { nom_client, telephone, produits, total, lien_whatsapp } = req.body;
    
    const reference = await genReference();
    
    const commande = await WhatsappCommande.create({
      nom_client,
      telephone,
      reference,
      nombre_articles: produits.length,
      sous_total: total,
      total: total, // Sera mis à jour si frais de livraison
      produits: produits.map(p => ({
        nom: p.nom,
        prix_unitaire: p.prix,
        quantite: p.quantite,
        prix_total: p.total,
        personnalisation: p.personnalisation || null
      })),
      lien_whatsapp: lien_whatsapp?.substring(0, 500) || null,
      statut: 'en_attente'
    });

    // Notification temps réel
    const io = req.app.get('io');
    io.to('admin').emit('whatsapp:new', commande);

    res.status(201).json(commande);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.getAll = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 20;
    const statut = req.query.statut || null;
    const offset = (page - 1) * limit;

    const where = {};
    if (statut) where.statut = statut;

    const { count, rows } = await WhatsappCommande.findAndCountAll({
      where,
      order: [['createdAt', 'DESC']],
      limit,
      offset
    });

    res.json({
      commandes: rows,
      total: count,
      page,
      pages: Math.ceil(count / limit)
    });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.getOne = async (req, res) => {
  try {
    const commande = await WhatsappCommande.findByPk(req.params.id);
    if (!commande) return res.status(404).json({ message: 'Non trouvée' });
    res.json(commande);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.updateStatut = async (req, res) => {
  try {
    const commande = await WhatsappCommande.findByPk(req.params.id);
    if (!commande) return res.status(404).json({ message: 'Non trouvée' });
    
    const updateData = { statut: req.body.statut };
    if (req.body.statut === 'contacte') updateData.date_contact = new Date();
    if (req.body.statut === 'confirmee') updateData.date_confirmation = new Date();
    if (req.body.statut === 'confirmee') updateData.traite = true;
    if (req.body.note_admin) updateData.note_admin = req.body.note_admin;
    
    await commande.update(updateData);
    res.json(commande);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.remove = async (req, res) => {
  try {
    const commande = await WhatsappCommande.findByPk(req.params.id);
    if (!commande) return res.status(404).json({ message: 'Non trouvée' });
    await commande.destroy();
    res.json({ message: 'Supprimée' });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};