module.exports = (sequelize, DataTypes) => {
  const Produit = sequelize.define('Produit', {
    categorie_id:     { type: DataTypes.INTEGER,      allowNull: false },
    nom:              { type: DataTypes.STRING(200),   allowNull: false },
    slug:             { type: DataTypes.STRING(200),   allowNull: false, unique: true },
    marque:           { type: DataTypes.STRING(100) },
    description:      { type: DataTypes.TEXT },
    prix_base:        { type: DataTypes.DECIMAL(10,2), allowNull: false },
    image_principale: { type: DataTypes.STRING(500) },
    actif:            { type: DataTypes.BOOLEAN, defaultValue: true }
  }, { tableName: 'produits', timestamps: true });
  Produit.associate = (db) => {
    Produit.belongsTo(db.Categorie,      { foreignKey: 'categorie_id' });
    Produit.hasMany(db.ProduitImage,     { foreignKey: 'produit_id', as: 'images' });
    Produit.hasMany(db.CommandeDetail,   { foreignKey: 'produit_id' });
  };
  return Produit;
};
