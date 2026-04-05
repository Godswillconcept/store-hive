const { resolve } = require("path");
const { Category, Product } = require("../models");
const { unlink } = require("fs");

let parentCategories = async (req, res) => {
  try {
    let categories = await Category.findAll({
      where: { parent_id: null },
      include: [
        {
          model: Category,
          as: "children",
          include: [
            {
              model: Category,
              as: "children",
            },
          ],
        },
      ],
    });

    if (req.headers.accept && req.headers.accept.includes("text/html")) {
      return res.render("categories", { categories, title: "Category Navigation" });
    }
    res.json({ success: true, data: categories });
  } catch (error) {
    if (req.headers.accept && req.headers.accept.includes("text/html")) {
      return res.render("error", { error: error.message });
    }
    res.status(500).json({ error: error.message });
  }
};

let productByCategory = async (req, res) => {
  try {
    let cat = await Category.findByPk(req.params.id);
    if (!cat) return res.status(404).json({ error: "Category not found" });

    // Get products for this category and all its subcategories
    const getChildIds = async (c) => {
      let ids = [c.id];
      let children = await Category.findAll({ where: { parent_id: c.id } });
      for (const child of children) {
        ids = [...ids, ...(await getChildIds(child))];
      }
      return ids;
    };

    let allCategoryIds = await getChildIds(cat);
    const products = await Product.findAll({
      where: { category_id: allCategoryIds }
    });
    res.json({ success: true, data: products });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

const { Op } = require("sequelize");

let allCategories = async (req, res) => {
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

    let { count, rows: categories } = await Category.findAndCountAll({
      where,
      limit,
      offset
    });

    res.json({
      success: true,
      data: categories,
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

let addCategory = async (req, res) => {
  res.send("Add category");
};

let saveCategory = async (req, res) => {
  let fileName;
  try {
    let { name, parent_id, description } = req.body;
    if (req.files && req.files.icon) {
      let file = req.files.icon;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/categories/" + fileName);
    }

    let cat = await Category.create({
      name,
      parent_id: parent_id ? Number(parent_id) : null,
      description,
      icon: fileName ? `categories/${fileName}` : null,
    });
    res.json({ success: true, data: cat });
  } catch (error) {
    console.log(error);
    if (fileName) {
      unlink(resolve("uploads", "categories", fileName), (err) =>
        console.log(err?.message || `Deleted ${fileName}`)
      );
    }
    res.json({ error: error.message });
  }
};

let editCategory = async (req, res) => {
  try {
    let { id } = req.params;
    let cat = await Category.findByPk(id);
    res.json({ success: true, data: cat });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateCategory = async (req, res) => {
  let { id } = req.params;
  let fileName;
  try {
    let { name, parent_id, description } = req.body;
    let updateData = { name, parent_id: parent_id ? Number(parent_id) : null, description };

    if (req.files && req.files.icon) {
      let file = req.files.icon;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/categories/" + fileName);
      updateData.icon = `categories/${fileName}`;
    }

    await Category.update(updateData, { where: { id } });
    let cat = await Category.findByPk(id);
    res.json({ success: true, data: cat });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteCategory = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Category.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let categoryDetail = async (req, res) => {
  try {
    const category = await Category.findByPk(req.params.id, {
      include: [
        {
          model: Category,
          as: "children",
        },
      ],
    });

    if (!category) {
      return res.status(404).json({ error: "Category not found" });
    }

    // Get all products for this category and its subcategories
    const getChildIds = async (cat) => {
      let ids = [cat.id];
      const children = await Category.findAll({ where: { parent_id: cat.id } });
      for (const child of children) {
        ids = [...ids, ...(await getChildIds(child))];
      }
      return ids;
    };

    const allCategoryIds = await getChildIds(category);
    const products = await Product.findAll({
      where: { category_id: allCategoryIds },
      include: [{ model: Category }],
    });

    const categoryWithProducts = {
      ...category.toJSON(),
      products,
    };

    res.json({ success: true, data: categoryWithProducts });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  parentCategories,
  productByCategory,
  allCategories,
  addCategory,
  saveCategory,
  editCategory,
  updateCategory,
  deleteCategory,
  categoryDetail,
};
