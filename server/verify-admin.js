const { User } = require('./models');
const bcrypt = require('bcrypt');

async function verify() {
  try {
    const user = await User.findOne({ where: { email: 'admin@ecommerce.com' } });
    if (!user) {
      console.log('User not found');
      return;
    }
    console.log('User found:', user.email);
    console.log('Hash in DB:', user.password);
    
    const password = 'admin123';
    const match = await bcrypt.compare(password, user.password);
    console.log('Password match:', match);
  } catch (error) {
    console.error(error);
  } finally {
    process.exit();
  }
}

verify();
