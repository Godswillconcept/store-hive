'use strict';
const {
  Model
} = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class Category extends Model {
    /**
     * Helper method for defining associations.
     * This method is not a part of Sequelize lifecycle.
     * The `models/index` file will call this method automatically.
     */
    static associate(models) {
      Category.hasMany(models.Product, { foreignKey: 'category_id' });
      Category.belongsTo(models.Category, { as: 'parent', foreignKey: 'parent_id' });
      Category.hasMany(models.Category, { as: 'children', foreignKey: 'parent_id' });
    }
  }
  Category.init({
    name: DataTypes.STRING,
    parent_id: DataTypes.INTEGER,
    description: DataTypes.STRING,
    icon: DataTypes.STRING
  }, {
    sequelize,
    modelName: 'Category',
    tableName: 'categories',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at'
  });
  return Category;
};