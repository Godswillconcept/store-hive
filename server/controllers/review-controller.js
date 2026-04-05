const { Review, User, Product } = require("../models");

let getReviews = async (req, res) => {
  try {
    let reviews = await Review.findAll({
      include: [User, Product]
    });
    res.json(reviews);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let getProductReviews = async (req, res) => {
  try {
    const { productId } = req.params;
    
    if (!productId) {
      return res.status(400).json({ error: "Product ID is required" });
    }
    
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    let { count, rows: reviews } = await Review.findAndCountAll({
      where: { product_id: productId },
      include: [
        {
          model: User,
          attributes: ["id", "first_name", "last_name", "image", "name"],
        },
      ],
      limit,
      offset,
      order: [["created_at", "DESC"]],
    });
    
    if (!reviews || reviews.length === 0) {
      return res.status(404).json({ message: "No reviews found for this product" });
    }
    
    res.json({ 
      success: true, 
      data: reviews,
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

let saveReview = async (req, res) => {
  try {
    let { product_id, user_id, rating, comment, review_date } = req.body;
    let r = await Review.create({
      product_id,
      user_id,
      rating,
      comment,
      review_date: review_date || new Date(),
    });
    res.json({ success: r });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let editReview = async (req, res) => {
  try {
    let { id } = req.params;
    let r = await Review.findByPk(id, { include: [User, Product] });
    res.json(r);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateReview = async (req, res) => {
  let { id } = req.params;
  try {
    let { product_id, user_id, rating, comment, review_date } = req.body;
    await Review.update({ product_id, user_id, rating, comment, review_date }, { where: { id } });
    let r = await Review.findByPk(id);
    res.json({ success: r });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteReview = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Review.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getReviews,
  getProductReviews,
  saveReview,
  editReview,
  updateReview,
  deleteReview,
};
