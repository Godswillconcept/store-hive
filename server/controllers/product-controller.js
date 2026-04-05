const { Product, Category, Supply, Vendor, sequelize } = require("../models");
const { unlink } = require("fs");
const { resolve } = require("path");
const { Op } = require("sequelize");

let getProducts = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 12;
    const { category_id, search } = req.query;
    const offset = (page - 1) * limit;

    const where = {};
    if (category_id) where.category_id = category_id;
    if (search) {
      where.name = {
        [Op.like]: `%${search}%`,
      };
    }

    const { count, rows: products } = await Product.findAndCountAll({
      where,
      include: [
        {
          model: Category,
        },
        {
          model: Supply,
          include: [Vendor],
        },
      ],
      limit,
      offset,
      distinct: true,
    });

    const formattedProducts = await Promise.all(
      products.map(async (p) => {
        const productJson = p.toJSON();
        productJson.vendors = p.Supplies ? p.Supplies.map((s) => s.Vendor) : [];
        productJson.stocks =
          (await Supply.sum("quantity", { where: { product_id: p.id } })) || 0;
        productJson.current_stock = p.quantity;
        return productJson;
      })
    );

    res.json({
      success: true,
      data: formattedProducts,
      meta: {
        total: count,
        page,
        limit,
        totalPages: Math.ceil(count / limit),
      },
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let latestProducts = async (req, res) => {
  try {
    let products = await Product.findAll({
      order: [['created_at', 'DESC']], // Changed from 'id' to 'created_at' and added from snippet
      limit: 8, // Changed from 5 to 8 and added from snippet
      include: [{ model: Supply, include: [Vendor] }]
    });

    const formattedProducts = await Promise.all(products.map(async (p) => {
      const productJson = p.toJSON();
      productJson.vendors = p.Supplies ? p.Supplies.map(s => s.Vendor) : [];
      productJson.stocks = await Supply.sum('quantity', { where: { product_id: p.id } }) || 0;
      return productJson;
    }));

    res.json({
      success: true,
      data: formattedProducts,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let topDeals = async (req, res) => {
  try {
    let topDealIds = await Supply.findAll({
      attributes: [
        'product_id',
        [sequelize.fn('SUM', sequelize.col('quantity')), 'total_stock']
      ],
      group: ['product_id'],
      order: [[sequelize.literal('total_stock'), 'DESC']],
      limit: 1
    });

    if (topDealIds.length === 0) return res.json([]);

    let products = await Product.findAll({
      where: { id: topDealIds[0].product_id },
      include: [{ model: Supply, include: [Vendor] }]
    });

    const formattedProducts = await Promise.all(products.map(async (p) => {
      const productJson = p.toJSON();
      productJson.vendors = p.Supplies ? p.Supplies.map(s => s.Vendor) : [];
      productJson.stocks = await Supply.sum('quantity', { where: { product_id: p.id } }) || 0;
      return productJson;
    }));

    res.json({
      success: true,
      data: formattedProducts,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let addProduct = async (req, res) => {
  res.send("Add Product");
};

let saveProduct = async (req, res) => {
  let fileName;
  try {
    let { name, brand, category_id, description, quantity, price } = req.body;
    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/products/" + fileName);
    }
    let p = await Product.create({
      name,
      brand,
      category_id: category_id ? Number(category_id) : null,
      description,
      quantity,
      price,
      image: fileName ? `products/${fileName}` : null,
    });
    res.json({ success: true, data: p });
  } catch (error) {
    console.log(error);
    if (fileName) {
      unlink(resolve("uploads", "products", fileName), (err) =>
        console.log(err?.message || `Deleted ${fileName}`)
      );
    }
    res.status(500).json({ error: error.message });
  }
};

let editProduct = async (req, res) => {
  try {
    let { id } = req.params;
    let p = await Product.findByPk(id);
    res.json({ success: true, data: p });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateProduct = async (req, res) => {
  let { id } = req.params;
  let fileName;
  try {
    let { name, brand, category_id, description, quantity, price } = req.body;
    let updateData = { name, brand, category_id, description, quantity, price };

    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/products/" + fileName);
      updateData.image = `products/${fileName}`;
    }

    await Product.update(updateData, { where: { id } });
    let p = await Product.findByPk(id); // Added from the provided snippet
    res.json({ success: true, data: p });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteProduct = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Product.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let productDetail = async (req, res) => {
  try {
    let { id } = req.params;
    let p = await Product.findByPk(id, {
      include: [
        { model: Supply, include: [Vendor] },
        { model: Vendor, attributes: ['id', 'name', 'email', 'phone', 'address'] }
      ]
    });
    if (!p) return res.status(404).json({ error: "Product not found" });

    const productJson = p.toJSON();
    productJson.vendors = p.Supplies ? p.Supplies.map(s => s.Vendor) : [];
    if (p.Vendor) {
       productJson.vendor = p.Vendor;
    }
    productJson.stocks = await Supply.sum('quantity', { where: { product_id: p.id } }) || 0;
    
    res.json({
      success: true,
      data: productJson,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let productSearch = async (req, res) => {
  try {
    let { search } = req.query;
    if (!search) return res.json([]);

    let products = await Product.findAll({
      where: {
        name: {
          [Op.like]: `%${search}%`
        }
      }
    });
    res.json({
      success: true,
      data: products,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getProducts,
  latestProducts,
  topDeals,
  addProduct,
  saveProduct,
  editProduct,
  updateProduct,
  deleteProduct,
  productDetail,
  productSearch,
};
