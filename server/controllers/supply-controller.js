const { Supply, Product, Vendor } = require("../models");

const { Op } = require("sequelize");

let getSupplies = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 12;
    const { search } = req.query;
    const offset = (page - 1) * limit;

    const where = {};
    // Supply typically doesn't have a direct name to search, maybe search by product name?
    // For now we'll support basic pagination.
    // If search is needed, we'd need to include Product with where clause.

    let { count, rows: supplies } = await Supply.findAndCountAll({
      where,
      include: [
        {
          model: Product,
          where: search ? { name: { [Op.like]: `%${search}%` } } : undefined
        }, 
        Vendor
      ],
      limit,
      offset,
      distinct: true
    });

    res.json({
      success: true,
      data: supplies,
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

let addSupply = async (req, res) => {
  res.send("Add Supply");
};

let saveSupply = async (req, res) => {
  try {
    let { product_id, vendor_id, quantity, date } = req.body;
    let productObj = await Product.findByPk(product_id);
    if (!productObj) return res.status(404).json({ error: "Product not found" });

    let price = Number(productObj.price);
    let totalAmount = price * quantity;

    let s = await Supply.create({
      product_id,
      vendor_id,
      quantity,
      date: date || new Date(),
      total_amount: totalAmount,
    });

    const supplyWithDetails = await Supply.findByPk(s.id, {
      include: [Product, Vendor]
    });

    res.json({ success: true, data: supplyWithDetails });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let editSupply = async (req, res) => {
  try {
    let { id } = req.params;
    let s = await Supply.findByPk(id, { include: [Product, Vendor] });
    res.json({ success: true, data: s });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateSupply = async (req, res) => {
  let { id } = req.params;
  try {
    let { product_id, vendor_id, quantity, date } = req.body;
    let productObj = await Product.findByPk(product_id);
    if (!productObj) return res.status(404).json({ error: "Product not found" });

    let totalAmount = Number(productObj.price) * quantity;
    await Supply.update({ product_id, vendor_id, quantity, date, total_amount: totalAmount }, { where: { id } });
    let s = await Supply.findByPk(id, { include: [Product, Vendor] });
    res.json({ success: true, data: s });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteSupply = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Supply.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let supplyDetail = async (req, res) => {
  try {
    let { id } = req.params;
    let s = await Supply.findByPk(id, { include: [Product, Vendor] });
    res.json({ success: true, data: s });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getSupplies,
  addSupply,
  saveSupply,
  editSupply,
  updateSupply,
  deleteSupply,
  supplyDetail,
};
