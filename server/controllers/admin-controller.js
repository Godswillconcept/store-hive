const { Order, User, Product, OrderDetail, sequelize } = require("../models");
const { Op } = require("sequelize");

const getDashboardStats = async (req, res) => {
  try {
    const totalOrders = await Order.count();
    const totalUsers = await User.count({ where: { is_admin: false } });
    
    const revenueResult = await Order.findAll({
      attributes: [
        [sequelize.fn('SUM', sequelize.col('total')), 'totalRevenue']
      ],
      raw: true
    });
    const totalRevenue = parseFloat(revenueResult[0].totalRevenue || 0);
    
    const avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;

    // Last 7 days sales for the chart
    const sevenDaysAgo = new Date();
    sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);

    const salesHistory = await Order.findAll({
      attributes: [
        [sequelize.fn('DATE', sequelize.col('created_at')), 'date'],
        [sequelize.fn('SUM', sequelize.col('total')), 'sales'],
        [sequelize.fn('COUNT', sequelize.col('id')), 'orders']
      ],
      where: {
        created_at: {
          [Op.gte]: sevenDaysAgo
        }
      },
      group: [sequelize.fn('DATE', sequelize.col('created_at'))],
      order: [[sequelize.fn('DATE', sequelize.col('created_at')), 'ASC']],
      raw: true
    });

    res.json({
      success: true,
      data: {
        stats: [
          { title: "Total Revenue", value: `$${totalRevenue.toLocaleString()}`, change: "+12.5%", isPositive: true },
          { title: "Total Orders", value: totalOrders.toLocaleString(), change: "+8.2%", isPositive: true },
          { title: "Active Users", value: totalUsers.toLocaleString(), change: "+15.3%", isPositive: true },
          { title: "Avg Order Value", value: `$${avgOrderValue.toFixed(2)}`, change: "-2.4%", isPositive: false },
        ],
        salesHistory
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const getRecentOrders = async (req, res) => {
  try {
    const orders = await Order.findAll({
      limit: 5,
      order: [['created_at', 'DESC']],
      include: [
        {
          model: User,
          attributes: ['first_name', 'last_name', 'email']
        }
      ]
    });

    const formattedOrders = orders.map(order => ({
      id: `ORD-${order.id}`,
      User: order.User.name,
      total: order.total || 0,
      order_date: order.order_date || order.created_at,
      status: order.status || "Pending"
    }));

    res.json({
      success: true,
      data: formattedOrders
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getDashboardStats,
  getRecentOrders
};
