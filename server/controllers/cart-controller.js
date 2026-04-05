const { Cart, CartDetail, Product } = require("../models");

const getCart = async (req, res) => {
  try {
    const user_id = req.user.id;
    let [cart] = await Cart.findOrCreate({
      where: { user_id },
      include: [
        {
          model: CartDetail,
          include: [Product],
        },
      ],
    });

    res.json({ success: true, data: cart });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const addToCart = async (req, res) => {
  try {
    const user_id = req.user.id;
    const { product_id, quantity = 1 } = req.body;

    let [cart] = await Cart.findOrCreate({ where: { user_id } });

    let [item, created] = await CartDetail.findOrCreate({
      where: { cart_id: cart.id, product_id },
      defaults: { quantity },
    });

    if (!created) {
      item.quantity += Number(quantity);
      await item.save();
    }

    const updatedCart = await Cart.findByPk(cart.id, {
      include: [{ model: CartDetail, include: [Product] }],
    });

    res.json({ success: true, data: updatedCart });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const updateCartQuantity = async (req, res) => {
  try {
    const { id } = req.params; // cart_detail.id
    const { quantity } = req.body;

    const item = await CartDetail.findByPk(id);
    if (!item) return res.status(404).json({ error: "Item not found" });

    item.quantity = Math.max(1, Number(quantity));
    await item.save();

    const updatedCart = await Cart.findByPk(item.cart_id, {
      include: [{ model: CartDetail, include: [Product] }],
    });

    res.json({ success: true, data: updatedCart });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const removeFromCart = async (req, res) => {
  try {
    const { id } = req.params; // cart_detail.id
    const item = await CartDetail.findByPk(id);
    if (!item) return res.status(404).json({ error: "Item not found" });

    const cartId = item.cart_id;
    await item.destroy();

    const updatedCart = await Cart.findByPk(cartId, {
      include: [{ model: CartDetail, include: [Product] }],
    });

    res.json({ success: true, data: updatedCart });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getCart,
  addToCart,
  updateCartQuantity,
  removeFromCart,
};
