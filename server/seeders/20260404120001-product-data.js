'use strict';

module.exports = {
  async up(queryInterface, Sequelize) {
    // 4. Products
    // Vendors: 1 (Tech Giant), 2 (Fashion Forward), 3 (Home Essentials)
    // Categories: 4 (Smartphones), 5 (Men's), 6 (Women's), 1 (Electronics), 3 (Home & Living)
    
    await queryInterface.bulkInsert('products', [
      {
        name: 'iPhone 15 Pro Max',
        category_id: 4,
        vendor_id: 1,
        brand: 'Apple',
        description: 'Titanium design, A17 Pro chip, Action button, and a more versatile Pro camera system.',
        price: 1199.99,
        quantity: 50,
        image: 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Samsung Galaxy S24 Ultra',
        category_id: 4,
        vendor_id: 1,
        brand: 'Samsung',
        description: 'The ultimate smartphone with AI-powered camera, titanium build, and integrated S Pen.',
        price: 1299.99,
        quantity: 40,
        image: 'https://images.unsplash.com/photo-1707062402179-880628e8312d?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: "Men's Classic White T-Shirt",
        category_id: 5,
        vendor_id: 2,
        brand: 'BasicWear',
        description: 'Premium organic cotton t-shirt for daily comfort and style.',
        price: 24.99,
        quantity: 200,
        image: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Summer Floral Dress',
        category_id: 6,
        vendor_id: 2,
        brand: 'Bloom',
        description: 'Light and airy floral print dress, perfect for summer outings.',
        price: 49.99,
        quantity: 100,
        image: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Ergonomic Desk Chair',
        category_id: 3,
        vendor_id: 3,
        brand: 'HomeFlex',
        description: 'Breathable mesh back with adjustable lumbar support and height.',
        price: 189.99,
        quantity: 30,
        image: 'https://images.unsplash.com/photo-1592078615290-033ee584e267?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Wireless Noise Canceling Headphones',
        category_id: 1,
        vendor_id: 1,
        brand: 'SoundPro',
        description: 'Industry-leading noise cancellation with 30 hours of battery life.',
        price: 349.99,
        quantity: 75,
        image: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      }
    ], {});
  },

  async down(queryInterface, Sequelize) {
    await queryInterface.bulkDelete('products', null, {});
  }
};
