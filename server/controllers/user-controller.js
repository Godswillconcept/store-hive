const { User } = require("../models");
const bcrypt = require('bcrypt');
const { unlink } = require('fs');
const { resolve } = require("path");
const { generateToken } = require("../utils/jwt-utils");

let getUsers = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const { count, rows: users } = await User.findAndCountAll({
      limit,
      offset,
      order: [['created_at', 'DESC']]
    });

    res.json({ 
      success: true, 
      data: users,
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

let saveUser = async (req, res) => {
  let fileName;
  try {
    let {
      first_name,
      last_name,
      email,
      address,
      password,
      phone,
      gender,
      dob,
    } = req.body;
    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/users/" + fileName);
    }
    let hash = await bcrypt.hash(password, 13);
    let usr = await User.create({
      first_name,
      last_name,
      email,
      address,
      password: hash,
      phone,
      gender,
      dob,
      image: fileName ? `users/${fileName}` : null
    });
    const token = generateToken(usr);
    console.log("New User saved");
    res.json({ success: true, data: usr, token });
  } catch (error) {
    console.log(error);
    if (fileName) {
      unlink(resolve('uploads', 'users', fileName),
        (err) => console.log(err?.message || `Deleted ${fileName}`),
      );
    }
    res.status(500).json({ success: false, error: error.message });
  }
};

let editUser = async (req, res) => {
  try {
    let { id } = req.params;
    let usr = await User.findByPk(id);
    res.json({ success: true, data: usr });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updateUser = async (req, res) => {
  let { id } = req.params;
  let fileName;
  try {
    let {
      first_name,
      last_name,
      // email, // Email update restricted
      address,
      password,
      phone,
      gender,
      dob,
    } = req.body;
    
    let updateData = {
      first_name,
      last_name,
      // username,
      // email,
      address,
      phone,
      gender,
      dob
    };

    if (password) {
      updateData.password = await bcrypt.hash(password, 13);
    }

    if (req.files && req.files.image) {
      let file = req.files.image;
      fileName =
        Number(new Date()).toString(32) +
        Math.random().toString().slice(2) +
        "." +
        file.name.split(".").pop();
      await file.mv("./uploads/users/" + fileName);
      updateData.image = `users/${fileName}`;
    }

    await User.update(updateData, { where: { id } });
    let usr = await User.findByPk(id);
    res.json({ success: true, data: usr });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deleteUser = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await User.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let userDetail = async (req, res) => {
  try {
    let { id } = req.params;
    let usr = await User.findByPk(id);
    res.json({ success: true, data: usr });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let loginUser = async (req, res) => {
  try {
    let { email, password } = req.body;
    console.log(`Login attempt: ${email}`);
    let userInfo = await User.findOne({ where: { email } });
    if (userInfo) {
      let hashedPassword = userInfo.password;
      console.log(`User found. Comparing passwords...`);
      let passwordMatch = bcrypt.compareSync(password, hashedPassword);
      console.log(`Password match result: ${passwordMatch}`);
      if (passwordMatch) {
        console.log("Password match!");
        const token = generateToken(userInfo);
        res.json({ success: true, data: userInfo, token });
      } else {
        console.log("Passwords do not match!");
        res.status(401).json({ success: false, error: "Passwords do not match!" });
      }
    } else {
      res.status(404).json({ success: false, error: "User not found!" });
    }
  } catch (error) {
    console.log(error);
    res.status(500).json({ success: false, error: "Internal Server Error" });
  }
}

let me = async (req, res) => {
  try {
    // req.user is attached by authMiddleware
    res.json({ success: true, data: req.user });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

module.exports = {
  getUsers,
  saveUser,
  editUser,
  updateUser,
  deleteUser,
  userDetail,
  loginUser,
  me,
};
