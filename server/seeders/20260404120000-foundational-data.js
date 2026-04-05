'use strict';

module.exports = {
  async up(queryInterface, Sequelize) {
    // 1. Users
    const users = await queryInterface.bulkInsert('users', [
      {
        first_name: 'System',
        last_name: 'Admin',
        email: 'admin@ecommerce.com',
        phone: '08123456789',
        password: '$2b$10$rqircDUbu8EAv02zYUnhGee1IFhEJWOZ2qpteTBNL4nXmsbw6Vnue',
        address: 'Admin Headquarters, Tech City',
        dob: '1990-01-01',
        gender: 'Male',
        is_admin: true,
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        first_name: 'John',
        last_name: 'Doe',
        email: 'john@example.com',
        phone: '08111111111',
        password: '$2b$10$/DIrOfDDOmsdvyMwSoG4XOccEO1Dl4msPgJeXUe.3YLvVJJlr68j2',
        address: '123 Main St, Springfield',
        dob: '1995-05-15',
        gender: 'Male',
        is_admin: false,
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        first_name: 'Jane',
        last_name: 'Smith',
        email: 'jane@example.com',
        phone: '08222222222',
        password: '$2b$10$/DIrOfDDOmsdvyMwSoG4XOccEO1Dl4msPgJeXUe.3YLvVJJlr68j2',
        address: '456 Elm St, Shelbyville',
        dob: '1998-10-20',
        gender: 'Female',
        is_admin: false,
        created_at: new Date(),
        updated_at: new Date()
      }
    ], {});

    // 2. Vendors
    await queryInterface.bulkInsert('vendors', [
      {
        name: 'Tech Giant Electronics',
        email: 'contact@techgiant.com',
        phone: '09110000000',
        password: '$2b$10$fJKL2S8iR5OV2aML6DzfUOXarhzhC6QBTskeYgZdJzOG7NAfF7Xna',
        address: 'Silicon Valley, CA',
        image: 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Fashion Forward',
        email: 'support@fashionforward.com',
        phone: '09120000000',
        password: '$2b$10$fJKL2S8iR5OV2aML6DzfUOXarhzhC6QBTskeYgZdJzOG7NAfF7Xna',
        address: 'Fashion Avenue, NY',
        image: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        name: 'Home Essentials Co.',
        email: 'info@homeessentials.com',
        phone: '09130000000',
        password: '$2b$10$fJKL2S8iR5OV2aML6DzfUOXarhzhC6QBTskeYgZdJzOG7NAfF7Xna',
        address: 'Industrial Park, TX',
        image: 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=500&q=80',
        created_at: new Date(),
        updated_at: new Date()
      }
    ], {});

    // 3. Categories
    await queryInterface.bulkInsert('categories', [
      {
        id: 1,
        name: 'Electronics',
        parent_id: null,
        description: 'Gadgets, appliances and tech accessories',
        icon: 'devices',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 2,
        name: 'Fashion',
        parent_id: null,
        description: 'Clothing, footwear and accessories',
        icon: 'checkroom',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 3,
        name: 'Home & Living',
        parent_id: null,
        description: 'Furniture, decor and home improvement',
        icon: 'home',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 4,
        name: 'Smartphones',
        parent_id: 1,
        description: 'Mobile phones and tablets',
        icon: 'smartphone',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 5,
        name: "Men's Clothing",
        parent_id: 2,
        description: 'T-shirts, jeans, and formal wear',
        icon: 'male',
        created_at: new Date(),
        updated_at: new Date()
      },
      {
        id: 6,
        name: "Women's Clothing",
        parent_id: 2,
        description: 'Dresses, tops, and skirts',
        icon: 'female',
        created_at: new Date(),
        updated_at: new Date()
      }
    ], {});
  },

  async down(queryInterface, Sequelize) {
    await queryInterface.bulkDelete('categories', null, {});
    await queryInterface.bulkDelete('vendors', null, {});
    await queryInterface.bulkDelete('users', null, {});
  }
};
