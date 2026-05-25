const path = require('path');
const fs   = require('fs');
const { Produit, Categorie, ProduitImage } = require('../models');
const { loadProductsFromDB } = require('./chat.controller');

exports.getAll = async (req, res) => {
  try {
    const page   = parseInt(req.query.page)  || 1;
    const limit  = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const { count, rows } = await Produit.findAndCountAll({
      include: [
        { model: Categorie,    attributes: ['id', 'nom'] },
        { model: ProduitImage, as: 'images', attributes: ['id', 'url', 'ordre'] }
      ],
      order:  [['createdAt', 'DESC']],
      limit,
      offset
    });

    res.json({
      produits: rows,
      total:    count,
      page,
      pages:    Math.ceil(count / limit),
      limit
    });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.getOne = async (req, res) => {
  try {
    const produit = await Produit.findByPk(req.params.id, {
      include: [
        { model: Categorie,    attributes: ['id', 'nom'] },
        { model: ProduitImage, as: 'images', attributes: ['id', 'url', 'ordre'] }
      ]
    });
    if (!produit) return res.status(404).json({ message: 'Produit non trouvé' });
    res.json(produit);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.create = async (req, res) => {
  try {
    const { categorie_id, nom, slug, marque, description, prix_base, actif } = req.body;
    const produit = await Produit.create({ categorie_id, nom, slug, marque, description, prix_base, actif });

    if (req.files && req.files.length > 0) {
      const images = [];
      for (let i = 0; i < req.files.length; i++) {
        const url = `/uploads/${req.files[i].filename}`;
        const img = await ProduitImage.create({ produit_id: produit.id, url, ordre: i });
        images.push(img);
      }
      await produit.update({ image_principale: images[0].url });
    }

    const result = await Produit.findByPk(produit.id, {
      include: [
        { model: Categorie,    attributes: ['id', 'nom'] },
        { model: ProduitImage, as: 'images', attributes: ['id', 'url', 'ordre'] }
      ]
    });

    const io = req.app.get('io');
    io.to('shop').emit('produit:added', result);
    io.to('admin').emit('produit:added', result);

    loadProductsFromDB();

    res.status(201).json(result);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.update = async (req, res) => {
  try {
    const produit = await Produit.findByPk(req.params.id);
    if (!produit) return res.status(404).json({ message: 'Produit non trouvé' });
    await produit.update(req.body);

    loadProductsFromDB();

    res.json(produit);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.remove = async (req, res) => {
  try {
    const produit = await Produit.findByPk(req.params.id);
    if (!produit) return res.status(404).json({ message: 'Produit non trouvé' });

    // 🔥 Supprimer les images du disque
    if (produit.image_principale) {
      const imgPath = path.join(__dirname, '../uploads', path.basename(produit.image_principale));
      if (fs.existsSync(imgPath)) fs.unlinkSync(imgPath);
    }

    const images = await ProduitImage.findAll({ where: { produit_id: produit.id } });
    for (const img of images) {
      const imgPath = path.join(__dirname, '../uploads', path.basename(img.url));
      if (fs.existsSync(imgPath)) fs.unlinkSync(imgPath);
      await img.destroy();
    }

    await produit.destroy();

    loadProductsFromDB();

    res.json({ message: 'Produit supprimé' });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.addImages = async (req, res) => {
  try {
    const produit = await Produit.findByPk(req.params.id);
    if (!produit) return res.status(404).json({ message: 'Produit non trouvé' });
    const files = req.files;
    if (!files || files.length === 0) return res.status(400).json({ message: 'Aucune image envoyée' });

    // 🔥 Supprimer l'ancienne image principale du disque
    if (produit.image_principale) {
      const oldPath = path.join(__dirname, '../uploads', path.basename(produit.image_principale));
      if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
    }

    const images = [];
    for (let i = 0; i < files.length; i++) {
      const url = `/uploads/${files[i].filename}`;
      const img = await ProduitImage.create({ produit_id: produit.id, url, ordre: i });
      images.push(img);
    }

    await produit.update({ image_principale: images[0].url });
    res.status(201).json(images);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.removeImage = async (req, res) => {
  try {
    const image = await ProduitImage.findByPk(req.params.imageId);
    if (!image) return res.status(404).json({ message: 'Image non trouvée' });
    const filePath = path.join(__dirname, '../uploads', path.basename(image.url));
    if (fs.existsSync(filePath)) fs.unlinkSync(filePath);
    await image.destroy();
    res.json({ message: 'Image supprimée' });
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};

exports.getBySlug = async (req, res) => {
  try {
    const produit = await Produit.findOne({
      where: { slug: req.params.slug },
      include: [
        { model: Categorie,    attributes: ['id', 'nom'] },
        { model: ProduitImage, as: 'images', attributes: ['id', 'url', 'ordre'] }
      ]
    });
    if (!produit) return res.status(404).json({ message: 'Produit non trouvé' });
    res.json(produit);
  } catch (err) {
    res.status(500).json({ message: 'Erreur serveur', error: err.message });
  }
};