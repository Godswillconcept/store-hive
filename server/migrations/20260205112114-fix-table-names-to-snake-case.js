'use strict';
/** @type {import('sequelize-cli').Migration} */
module.exports = {
  async up(queryInterface, Sequelize) {
    const tableMappings = {
      'Users': 'users',
      'Vendors': 'vendors',
      'Categories': 'categories',
      'Products': 'products',
      'Orders': 'orders',
      'OrderDetails': 'order_details',
      'Payments': 'payments',
      'Carts': 'carts',
      'CartDetails': 'cart_details',
      'Reviews': 'reviews',
      'Supplies': 'supplies',
      'Wishlists': 'wishlists'
    };

    for (const [oldName, newName] of Object.entries(tableMappings)) {
      try {
        await queryInterface.renameTable(oldName, newName);
      } catch (err) {
        // Table might not exist or already be renamed
      }
    }
  },
  async down(queryInterface, Sequelize) {
    // Optional: reverse renaming
  }
};
