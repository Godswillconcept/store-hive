const clientRouter = require("express").Router();
const { loginUser, saveUser, me } = require("../controllers/user-controller");
const { getProductReviews, saveReview } = require("../controllers/review-controller");
const { saveOrder, orderByUser } = require("../controllers/order-controller");
const { verifyTransaction } = require("../controllers/payment-controller");
const authMiddleware = require("../middleware/auth-middleware");
const {
  getProducts,
  productDetail,
  latestProducts,
  topDeals,
  productSearch,
} = require("../controllers/product-controller");
const {
  parentCategories,
  productByCategory,
} = require("../controllers/category-controller");

clientRouter.get("/products", getProducts);
clientRouter.get("/products/latest", latestProducts);
clientRouter.get("/products/top-deals", topDeals);
clientRouter.get("/products/detail/:id", productDetail);
clientRouter.get("/products/search", productSearch);

clientRouter.post("/user/login", loginUser);
clientRouter.post("/user/register", saveUser);
clientRouter.get("/user/me", authMiddleware, me);
clientRouter.get("/user/stats", authMiddleware, require("../controllers/profile-controller").getProfileStats);
clientRouter.post("/user/update/:id", authMiddleware, require("../controllers/user-controller").updateUser);

clientRouter.get("/categories/parents", parentCategories);
clientRouter.get("/categories/detail/:id", require("../controllers/category-controller").categoryDetail);
clientRouter.get("/categories/products/:id", productByCategory);

clientRouter.get("/reviews/:productId", getProductReviews);
clientRouter.post("/reviews/save", saveReview);

clientRouter.post("/orders/save", saveOrder);
clientRouter.get("/orders/user/:user_id", orderByUser);
clientRouter.get("/payment/verify/:reference", verifyTransaction);

const { getCart, addToCart, updateCartQuantity, removeFromCart } = require("../controllers/cart-controller");
clientRouter.get("/cart", authMiddleware, getCart);
clientRouter.post("/cart/add", authMiddleware, addToCart);
clientRouter.post("/cart/update/:id", authMiddleware, updateCartQuantity);
clientRouter.delete("/cart/item/:id", authMiddleware, removeFromCart);

const { getWishlist, addToWishlist, removeFromWishlist, clearWishlist } = require("../controllers/wishlist-controller");
clientRouter.get("/wishlist", authMiddleware, getWishlist);
clientRouter.post("/wishlist/add", authMiddleware, addToWishlist);
clientRouter.delete("/wishlist/item/:productId", authMiddleware, removeFromWishlist);
clientRouter.delete("/wishlist/clear", authMiddleware, clearWishlist);

module.exports = clientRouter;
