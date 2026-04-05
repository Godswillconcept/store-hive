'use strict';
const {
  Model
} = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class Supply extends Model {
    /**
     * Helper method for defining associations.
     * This method is not a part of Sequelize lifecycle.
     * The `models/index` file will call this method automatically.
     */
    static associate(models) {
      Supply.belongsTo(models.Product, { foreignKey: 'product_id' });
      Supply.belongsTo(models.Vendor, { foreignKey: 'vendor_id' });
    }
  }
  Supply.init({
    product_id: DataTypes.INTEGER,
    vendor_id: DataTypes.INTEGER,
    quantity: DataTypes.INTEGER,
    total_amount: DataTypes.DECIMAL(10, 2),
    date: DataTypes.DATE
  }, {
    sequelize,
    modelName: 'Supply',
    tableName: 'supplies',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at'
  });
  return Supply;
};