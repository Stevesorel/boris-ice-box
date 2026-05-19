module.exports = (sequelize, DataTypes) => {
  const ProduitImage = sequelize.define('ProduitImage', {
    produit_id: { type: DataTypes.INTEGER,    allowNull: false },
    url:        { type: DataTypes.STRING(500), allowNull: false },
    ordre:      { type: DataTypes.INTEGER,    defaultValue: 0 }
  }, { tableName: 'produit_images', timestamps: false });
  ProduitImage.associate = (db) => {
    ProduitImage.belongsTo(db.Produit, { foreignKey: 'produit_id' });
  };
  return ProduitImage;
};
