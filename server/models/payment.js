'use strict';
const {
  Model
} = require('sequelize');
module.exports = (sequelize, DataTypes) => {
  class Payment extends Model {
    /**
     * Helper method for defining associations.
     * This method is not a part of Sequelize lifecycle.
     * The `models/index` file will call this method automatically.
     */
    static associate(models) {
      Payment.belongsTo(models.Order, { foreignKey: 'order_id' });
    }
  }
  Payment.init({
    order_id: DataTypes.INTEGER,
    payment_date: DataTypes.DATE,
    payment_amount: DataTypes.DECIMAL(10, 2),
    payment_method: DataTypes.ENUM('Credit/Debit_card', 'PayPal', 'COD')
  }, {
    sequelize,
    modelName: 'Payment',
    tableName: 'payments',
    timestamps: true,
    createdAt: 'created_at',
    updatedAt: 'updated_at'
  });
  return Payment;
};