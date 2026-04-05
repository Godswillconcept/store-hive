'use strict';

/** @type {import('sequelize-cli').Migration} */
module.exports = {
  async up (queryInterface, Sequelize) {
    await queryInterface.changeColumn('reviews', 'rating', {
      type: Sequelize.INTEGER,
      allowNull: false,
      defaultValue: 5
    });
  },

  async down (queryInterface, Sequelize) {
    await queryInterface.changeColumn('reviews', 'rating', {
      type: Sequelize.ENUM('one', 'two', 'three', 'four', 'five'),
      allowNull: false,
      defaultValue: 'five'
    });
  }
};
