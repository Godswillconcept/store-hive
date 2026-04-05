const express = require("express");
const {
  getProducts,
  addProduct,
  saveProduct,
  editProduct,
  updateProduct,
  deleteProduct,
} = require("../controllers/product-controller");
const {
  getSupplies,
  addSupply,
  saveSupply,
  editSupply,
  updateSupply,
  deleteSupply,
  supplyDetail,
} = require("../controllers/supply-controller");
const {
  allCategories,
  addCategory,
  saveCategory,
  editCategory,
  updateCategory,
  deleteCategory,
} = require("../controllers/category-controller");
const {
  getVendors,
  addVendor,
  saveVendor,
  editVendor,
  updateVendor,
  deleteVendor,
  vendorDetail,
} = require("../controllers/vendor-controller");
const {
  getUsers,
  saveUser,
  editUser,
  updateUser,
  deleteUser,
} = require("../controllers/user-controller");
const {
  getOrders,
  addOrder,
  saveOrder,
  editOrder,
  updateOrder,
  deleteOrder,
  orderDetail
} = require("../controllers/order-controller");
const adminRouter = express.Router();

//product route
adminRouter.get("/products", getProducts);
adminRouter.get("/products/add", addProduct);
adminRouter.post("/products/save", saveProduct);
adminRouter.get("/products/edit/:id", editProduct);
adminRouter.post("/products/update/:id", updateProduct);
adminRouter.get("/products/delete/:id", deleteProduct);

//vendor route
adminRouter.get("/vendors", getVendors);
adminRouter.get("/vendors/add", addVendor);
adminRouter.post("/vendors/save", saveVendor);
adminRouter.get("/vendors/edit/:id", editVendor);
adminRouter.post("/vendors/update/:id", updateVendor);
adminRouter.get("/vendors/delete/:id", deleteVendor);
adminRouter.get("/vendors/detail/:id", vendorDetail);

//category route
adminRouter.get("/categories", allCategories);
adminRouter.get("/categories/add", addCategory);
adminRouter.post("/categories/save", saveCategory);
adminRouter.get("/categories/edit/:id", editCategory);
adminRouter.post("/categories/update/:id", updateCategory);
adminRouter.get("/categories/delete/:id", deleteCategory);

//user route
adminRouter.get("/users", getUsers);
adminRouter.post("/users/save", saveUser);
adminRouter.get("/users/edit/:id", editUser);
adminRouter.post("/users/update/:id", updateUser);
adminRouter.get("/users/delete/:id", deleteUser);

//supply route
adminRouter.get("/supplies", getSupplies);
adminRouter.get("/supplies/add", addSupply);
adminRouter.post("/supplies/save", saveSupply);
adminRouter.get("/supplies/edit/:id", editSupply);
adminRouter.post("/supplies/update/:id", updateSupply);
adminRouter.get("/supplies/delete/:id", deleteSupply);
adminRouter.get("/supplies/detail/:id", supplyDetail);

//order route
adminRouter.get("/orders", getOrders);
adminRouter.get("/orders/detail/:id", orderDetail);

//dashboard route
const { getDashboardStats, getRecentOrders } = require("../controllers/admin-controller");
adminRouter.get("/dashboard/stats", getDashboardStats);
adminRouter.get("/dashboard/recent-orders", getRecentOrders);

module.exports = adminRouter;
