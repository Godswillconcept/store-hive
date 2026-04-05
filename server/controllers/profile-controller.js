const { Order, Wishlist, Review } = require("../models");

const getProfileStats = async (req, res) => {
  try {
    const userId = req.user.id;
    
    const [orderCount, wishlistCount, reviewCount] = await Promise.all([
      Order.count({ where: { user_id: userId } }),
      Wishlist.count({ where: { user_id: userId } }),
      Review.count({ where: { user_id: userId } })
    ]);

    res.json({
      success: true,
      data: {
        orderCount,
        wishlistCount,
        reviewCount,
        loyaltyPoints: 1250 // Still hardcoded as per lack of model field, but grouped here
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = { getProfileStats };
