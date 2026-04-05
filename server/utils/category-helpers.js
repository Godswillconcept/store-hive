// Helper function to recursively get all child category IDs
const getChildCategoryIds = async (categoryId) => {
  const ids = [categoryId];
  const children = await Category.findAll({ where: { parent_id: categoryId } });
  
  for (const child of children) {
    const childIds = await getChildCategoryIds(child.id);
    ids.push(...childIds);
  }
  
  return ids;
};

// Helper function to transform category data for API response
const transformCategoryData = (category) => {
  if (!category) return null;
  
  return {
    id: category.id,
    name: category.name,
    description: category.description,
    image: category.image,
    parent_id: category.parent_id,
    children: category.children ? category.children.map(transformCategoryData) : [],
    products: category.products ? category.products.map(transformProductData) : [],
    createdAt: category.createdAt,
    updatedAt: category.updatedAt
  };
};

// Helper function to transform product data
const transformProductData = (product) => {
  if (!product) return null;
  
  return {
    id: product.id,
    name: product.name,
    description: product.description,
    image: product.image,
    price: parseFloat(product.price),
    category_id: product.category_id,
    createdAt: product.createdAt,
    updatedAt: product.updatedAt
  };
};

module.exports = {
  getChildCategoryIds,
  transformCategoryData,
  transformProductData
};
