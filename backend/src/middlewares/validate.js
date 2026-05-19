exports.validateProduit = (req, res, next) => {
  const { nom, slug, categorie_id, prix_base } = req.body;
  const errors = [];
  if (!nom)          errors.push('nom est requis');
  if (!slug)         errors.push('slug est requis');
  if (!categorie_id) errors.push('categorie_id est requis');
  if (!prix_base)    errors.push('prix_base est requis');
  if (errors.length) return res.status(400).json({ message: 'Données invalides', errors });
  next();
};

exports.validateCategorie = (req, res, next) => {
  const { nom, slug } = req.body;
  const errors = [];
  if (!nom)  errors.push('nom est requis');
  if (!slug) errors.push('slug est requis');
  if (errors.length) return res.status(400).json({ message: 'Données invalides', errors });
  next();
};

exports.validateCommande = (req, res, next) => {
  const { nom_client, telephone, adresse, zone_id, produits } = req.body;
  const errors = [];
  if (!nom_client)               errors.push('nom_client est requis');
  if (!telephone)                errors.push('telephone est requis');
  if (!adresse)                  errors.push('adresse est requis');
  if (!zone_id)                  errors.push('zone_id est requis');
  if (!produits || !produits.length) errors.push('produits est requis');
  if (errors.length) return res.status(400).json({ message: 'Données invalides', errors });
  next();
};

exports.validateZone = (req, res, next) => {
  const { nom, frais } = req.body;
  const errors = [];
  if (!nom)   errors.push('nom est requis');
  if (!frais) errors.push('frais est requis');
  if (errors.length) return res.status(400).json({ message: 'Données invalides', errors });
  next();
};
