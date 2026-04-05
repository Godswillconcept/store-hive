'use strict';

module.exports = {
  async up(queryInterface, Sequelize) {
    // 5. Orders for John (User 2) and Jane (User 3)
    await queryInterface.bulkInsert('orders', [
      {
        id: 1,
        user_id: 2,
        order_date: new Date(Date.now() - 86400000 * 2), // 2 days ago
        status: 'Delivered',
        total: 1224.98, // iPhone 15 + T-shirt
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 2,
        user_id: 2,
        order_date: new Date(Date.now() - 3600000 * 5), // 5 hours ago
        status: 'Processing',
        total: 349.99, // Headphones
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 3,
        user_id: 3,
        order_date: new Date(Date.now() - 86400000), // Yesterday
        status: 'Pending',
        total: 1349.98, // Samsung S24 + Floral Dress
        created_at: new Date(),
        updated_at: new Date()
      }
    ], {});

    // 6. Order Details
    await queryInterface.bulkInsert('order_details', [
      { order_id: 1, product_id: 1, quantity: 1, total_amount: 1199.99, created_at: new Date(), updated_at: new Date() },
      { order_id: 1, product_id: 3, quantity: 1, total_amount: 24.99, created_at: new Date(), updated_at: new Date() },
      { order_id: 2, product_id: 6, quantity: 1, total_amount: 349.99, created_at: new Date(), updated_at: new Date() },
      { order_id: 3, product_id: 2, quantity: 1, total_amount: 1299.99, created_at: new Date(), updated_at: new Date() },
      { order_id: 3, product_id: 4, quantity: 1, total_amount: 49.99, created_at: new Date(), updated_at: new Date() }
    ], {});

    // 7. Payments
    await queryInterface.bulkInsert('payments', [
      { order_id: 1, payment_date: new Date(), payment_amount: 1224.98, payment_method: 'Credit/Debit_card', created_at: new Date(), updated_at: new Date() },
      { order_id: 2, payment_date: new Date(), payment_amount: 349.99, payment_method: 'PayPal', created_at: new Date(), updated_at: new Date() },
      { order_id: 3, payment_date: null, payment_amount: 1349.98, payment_method: 'COD', created_at: new Date(), updated_at: new Date() }
    ], {});

    // 8. Reviews
    await queryInterface.bulkInsert('reviews', [
      { user_id: 2, product_id: 1, rating: 5, comment: 'Incredible phone! Best purchase ever.', review_date: new Date(), created_at: new Date(), updated_at: new Date() },
      { user_id: 3, product_id: 4, rating: 4, comment: 'Loved the dress, but it runs a bit large.', review_date: new Date(), created_at: new Date(), updated_at: new Date() },
      { user_id: 2, product_id: 6, rating: 5, comment: 'Perfect sound quality!', review_date: new Date(), created_at: new Date(), updated_at: new Date() }
    ], {});

    // 9. Supplies (Incoming stock)
    await queryInterface.bulkInsert('supplies', [
      { product_id: 1, vendor_id: 1, quantity: 20, total_amount: 20000.00, date: new Date(), created_at: new Date(), updated_at: new Date() },
      { product_id: 5, vendor_id: 3, quantity: 10, total_amount: 1500.00, date: new Date(), created_at: new Date(), updated_at: new Date() }
    ], {});

    // 10. Wishlists
    await queryInterface.bulkInsert('wishlists', [
      { user_id: 2, product_id: 5, created_at: new Date(), updated_at: new Date() },
      { user_id: 3, product_id: 1, created_at: new Date(), updated_at: new Date() }
    ], {});
  },

  async down(queryInterface, Sequelize) {
    await queryInterface.bulkDelete('wishlists', null, {});
    await queryInterface.bulkDelete('supplies', null, {});
    await queryInterface.bulkDelete('reviews', null, {});
    await queryInterface.bulkDelete('payments', null, {});
    await queryInterface.bulkDelete('order_details', null, {});
    await queryInterface.bulkDelete('orders', null, {});
  }
};
