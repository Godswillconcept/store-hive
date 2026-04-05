const { Order, Product, OrderDetail, User, Payment, sequelize } = require("../models");

const { Op } = require("sequelize");

let getOrders = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 12;
    const { search } = req.query;
    const offset = (page - 1) * limit;

    const where = {};
    // Search by order ID or potentially user name if User included
    if (search) {
       // Assuming simple search by ID for now, or status
       where[Op.or] = [
         { status: { [Op.like]: `%${search}%` } },
         // { id: search } // only if search is numeric, might error if string
       ];
    }

    let { count, rows: orders } = await Order.findAndCountAll({
      where,
      include: [
        {
          model: OrderDetail,
          include: [Product]
        },
        {
          model: User,
          attributes: ['id', 'first_name', 'last_name', 'email', 'name'] // Select necessary fields
        }
      ],
      limit,
      offset,
      distinct: true,
      order: [['created_at', 'DESC']]
    });

    res.json({
      success: true,
      data: orders,
      meta: {
        total: count,
        page,
        limit,
        totalPages: Math.ceil(count / limit)
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let addOrder = async (req, res) => {
  res.send("Add Order");
};

let saveOrder = async (req, res) => {
  const { user_id, detail } = req.body;
  const t = await sequelize.transaction();

  try {
    let total = 0;
    const orderItemsData = [];

    for (const item of detail) {
      const p = await Product.findByPk(item.product_id, { transaction: t });
      if (!p) {
        throw new Error(`Product with ID ${item.product_id} not found`);
      }
      total += Number(p.price) * item.quantity;
      orderItemsData.push({
        product_id: item.product_id,
        quantity: item.quantity,
        total_amount: Number(p.price) * item.quantity
      });
    }

    const o = await Order.create({
      user_id,
      order_date: new Date(),
      status: req.body.payment_reference ? "Paid" : "Pending", // Update status if paid
      total: total
    }, { transaction: t });

    for (const itemData of orderItemsData) {
      await OrderDetail.create({
        ...itemData,
        order_id: o.id
      }, { transaction: t });
    }

    if (req.body.payment_reference) {
        await Payment.create({
            order_id: o.id,
            payment_date: new Date(),
            payment_amount: total,
            payment_method: 'Credit/Debit_card' // Defaulting to card for Paystack
        }, { transaction: t });
    }

    await t.commit();

    const orderWithDetails = await Order.findByPk(o.id, {
      include: [
        {
          model: OrderDetail,
          include: [Product]
        }
      ]
    });

    console.log("Order saved successfully!");
    res.json({ success: orderWithDetails });
  } catch (error) {
    await t.rollback();
    console.error(error);
    res.status(500).json({ error: error.message });
  }
};

let editOrder = async (req, res) => {
  try {
    let { id } = req.params;
    let o = await Order.findByPk(id);
    res.json({ success: true, data: o });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateOrder = async (req, res) => {
  let { id } = req.params;
  try {
    let { user_id, order_date, status, total } = req.body;
    await Order.update({ user_id, order_date, status, total }, { where: { id } });
    let o = await Order.findByPk(id);
    res.json({ success: true, data: o });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteOrder = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Order.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let orderDetail = async (req, res) => {
  try {
    let { id } = req.params;
    let o = await Order.findByPk(id, {
      include: [
        {
          model: OrderDetail,
          as: 'detail',
          include: [Product]
        }
      ]
    });
    res.json({ success: true, data: o });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let orderByUser = async (req, res) => {
  try {
    let { user_id } = req.params;
    let orders = await Order.findAll({
      where: { user_id },
      include: [
        {
          model: OrderDetail,
          as: 'detail',
          include: [Product]
        }
      ]
    });
    res.json({ success: true, data: orders });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getOrders,
  addOrder,
  saveOrder,
  editOrder,
  updateOrder,
  deleteOrder,
  orderDetail,
  orderByUser,
};
