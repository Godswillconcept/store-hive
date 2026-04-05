const { Wishlist, Product, Vendor } = require("../models");

const getWishlist = async (req, res) => {
  try {
    const user_id = req.user.id;
    const wishlist = await Wishlist.findAll({
      where: { user_id },
      include: [
        {
          model: Product,
          attributes: ['id', 'name', 'price', 'image', 'quantity', 'vendor_id'],
          include: [{ model: Vendor, attributes: ['id', 'name'] }]
        }
      ],
      order: [['created_at', 'DESC']]
    });

    res.json({ success: true, data: wishlist });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const addToWishlist = async (req, res) => {
  try {
    const user_id = req.user.id;
    const { product_id } = req.body;

    if (!product_id) {
      return res.status(400).json({ error: "Product ID is required" });
    }

    const [item, created] = await Wishlist.findOrCreate({
      where: { user_id, product_id },
      defaults: { user_id, product_id }
    });

    if (!created) {
      return res.status(200).json({ success: true, message: "Product already in wishlist", data: item });
    }

    const newItem = await Wishlist.findByPk(item.id, {
      include: [Product]
    });

    res.status(201).json({ success: true, data: newItem });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const removeFromWishlist = async (req, res) => {
  try {
    const user_id = req.user.id;
    const { productId } = req.params;

    const deleted = await Wishlist.destroy({
      where: { user_id, product_id: productId }
    });

    if (!deleted) {
      return res.status(404).json({ error: "Item not found in wishlist" });
    }

    res.json({ success: true, message: "Removed from wishlist" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const clearWishlist = async (req, res) => {
  try {
    const user_id = req.user.id;
    await Wishlist.destroy({ where: { user_id } });
    res.json({ success: true, message: "Wishlist cleared" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getWishlist,
  addToWishlist,
  removeFromWishlist,
  clearWishlist
};
