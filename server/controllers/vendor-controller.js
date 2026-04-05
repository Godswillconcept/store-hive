const { Vendor, Product, Supply } = require("../models");
const { unlink } = require("fs");
const { resolve } = require("path");

const { Op } = require("sequelize");

let getVendors = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 12;
    const { search } = req.query;
    const offset = (page - 1) * limit;

    const where = {};
    if (search) {
      where.name = {
        [Op.like]: `%${search}%`
      };
    }

    let { count, rows: vendors } = await Vendor.findAndCountAll({
      where,
      include: [
        {
          model: Supply,
          include: [Product]
        }
      ],
      limit,
      offset,
      distinct: true
    });

    const formattedVendors = vendors.map(v => {
      const vendorJson = v.toJSON();
      // Sequelize standard association name is Capitalized 'Supplies'
      const supplies = v.Supplies || [];
      
      vendorJson.products = supplies.map(s => s.Product).filter(p => p !== null);
      // Calculate total supplies (count of transactions)
      vendorJson.total_supplies = supplies.length;
      // Calculate total quantity supplied
      vendorJson.total_quantity = supplies.reduce((sum, s) => sum + (Number(s.quantity) || 0), 0);
      
      return vendorJson;
    });

    res.json({
      success: true,
      data: formattedVendors,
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

let addVendor = async (req, res) => {
  res.send("Add Vendor");
};

let saveVendor = async (req, res) => {
  let fileName;
  try {
    let { name, email, address, phone } = req.body;
    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/vendors/" + fileName);
    }

    let v = await Vendor.create({
      name,
      email,
      address,
      phone,
      image: fileName ? `vendors/${fileName}` : null,
    });
    res.json({ success: true, data: v });
  } catch (error) {
    console.log(error);
    if (fileName) {
      unlink(resolve("uploads", "vendors", fileName), (err) =>
        console.log(err?.message || `Deleted ${fileName}`)
      );
    }
    res.status(500).json({ error: error.message });
  }
};

let editVendor = async (req, res) => {
  try {
    let { id } = req.params;
    let v = await Vendor.findByPk(id);
    res.json({ success: true, data: v });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateVendor = async (req, res) => {
  let { id } = req.params;
  let fileName;
  try {
    let { name, email, address, phone } = req.body;
    let updateData = { name, email, address, phone };

    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/vendors/" + fileName);
      updateData.image = `vendors/${fileName}`;
    }

    await Vendor.update(updateData, { where: { id } });
    let v = await Vendor.findByPk(id);
    res.json({ success: true, data: v });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteVendor = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Vendor.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let vendorDetail = async (req, res) => {
  try {
    let { id } = req.params;
    let v = await Vendor.findByPk(id, {
      include: [
        {
          model: Supply,
          include: [Product]
        }
      ]
    });
    if (!v) return res.status(404).json({ error: "Vendor not found" });

    const vendorJson = v.toJSON();
    vendorJson.products = v.Supplies ? v.Supplies.map(s => s.Product).filter(p => p !== null) : [];
    
    res.json({ success: true, data: vendorJson });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getVendors,
  addVendor,
  saveVendor,
  editVendor,
  updateVendor,
  deleteVendor,
  vendorDetail,
};
