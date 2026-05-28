const { Commande, CommandeDetail, Client, ZoneLivraison, Produit } = require('../models');

const ExcelJS = require('exceljs');

const PDFDocument = require('pdfkit');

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


exports.remove = async (req, res) => {
  try {
    const commande = await Commande.findByPk(req.params.id);
    if (!commande) return res.status(404).json({ message: 'Commande non trouvée' });
    
    // Supprimer d'abord les détails
    await CommandeDetail.destroy({ where: { commande_id: commande.id } });
    // Puis la commande
    await commande.destroy();
    
    res.json({ message: 'Commande supprimée' });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};


exports.exportExcel = async (req, res) => {
  try {
    const commandes = await Commande.findAll({
      include: [
        { model: Client },
        { model: ZoneLivraison },
        { model: CommandeDetail }
      ],
      order: [['createdAt', 'DESC']]
    });

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Commandes');

    sheet.columns = [
      { header: 'Référence', key: 'reference', width: 15 },
      { header: 'Client', key: 'client', width: 20 },
      { header: 'Téléphone', key: 'telephone', width: 15 },
      { header: 'Adresse', key: 'adresse', width: 25 },
      { header: 'Zone', key: 'zone', width: 15 },
      { header: 'Total', key: 'total', width: 15 },
      { header: 'Statut', key: 'statut', width: 15 },
      { header: 'Date', key: 'date', width: 20 }
    ];

    commandes.forEach(c => {
      sheet.addRow({
        reference: c.reference,
        client: c.nom_client,
        telephone: c.telephone,
        adresse: c.adresse,
        zone: c.ZoneLivraison?.nom || '-',
        total: `${Number(c.total).toLocaleString('fr-FR')} FCFA`,
        statut: c.statut,
        date: new Date(c.createdAt).toLocaleDateString('fr-FR')
      });
    });

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=commandes.xlsx');
    await workbook.xlsx.write(res);
    res.end();
  } catch (err) {
    res.status(500).json({ message: 'Erreur export', error: err.message });
  }
};

exports.exportPdf = async (req, res) => {
  try {
    const commandes = await Commande.findAll({
      include: [
        { model: Client },
        { model: ZoneLivraison },
        { model: CommandeDetail }
      ],
      order: [['createdAt', 'DESC']]
    });

    const doc = new PDFDocument({ margin: 30, size: 'A4', layout: 'landscape' });
    
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', 'attachment; filename=commandes.pdf');
    doc.pipe(res);

    // Titre
    doc.fontSize(18).text('Boris IceBox - Commandes', { align: 'center' });
    doc.moveDown();

    // En-têtes
    const startX = 20;
    let y = doc.y;
    const cols = [
      { label: 'Référence', w: 80 },
      { label: 'Client', w: 100 },
      { label: 'Téléphone', w: 90 },
      { label: 'Adresse', w: 120 },
      { label: 'Zone', w: 80 },
      { label: 'Total', w: 80 },
      { label: 'Statut', w: 80 },
      { label: 'Date', w: 90 }
    ];

    doc.fontSize(9).font('Helvetica-Bold');
    let x = startX;
    cols.forEach(col => {
      doc.text(col.label, x, y, { width: col.w, align: 'left' });
      x += col.w;
    });
    doc.moveDown(0.5);
    
    // Ligne
    y = doc.y;
    doc.moveTo(startX, y).lineTo(startX + cols.reduce((a, c) => a + c.w, 0), y).stroke();
    doc.moveDown(0.5);

    // Données
    doc.font('Helvetica').fontSize(8);
    commandes.forEach(c => {
      y = doc.y;
      x = startX;
      
      // Vérifier si on change de page
      if (y > 520) {
        doc.addPage();
        y = 30;
      }

      const row = [
        c.reference,
        c.nom_client?.substring(0, 15) || '-',
        c.telephone,
        c.adresse?.substring(0, 20) || '-',
        c.ZoneLivraison?.nom || '-',
        `${Number(c.total).toLocaleString('fr-FR')} F`,
        c.statut,
        new Date(c.createdAt).toLocaleDateString('fr-FR')
      ];

      row.forEach((val, i) => {
        doc.text(val, x, y, { width: cols[i].w, align: 'left' });
        x += cols[i].w;
      });
      doc.moveDown(0.3);
    });

    doc.end();
  } catch (err) {
    res.status(500).json({ message: 'Erreur export PDF', error: err.message });
  }
};