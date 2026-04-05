const { Payment, Order } = require("../models");
const https = require('https');

let getPayments = async (req, res) => {
  try {
    let payments = await Payment.findAll({ include: [Order] });
    res.json(payments);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let addPayment = async (req, res) => {
  res.send("Add Payment");
};

let savePayment = async (req, res) => {
  try {
    let { order_id, payment_date, payment_amount, payment_method } = req.body;

    let p = await Payment.create({ 
      order_id, 
      payment_date: payment_date || new Date(), 
      payment_amount, 
      payment_method 
    });

    const paymentWithOrder = await Payment.findByPk(p.id, { include: [Order] });
    res.json(paymentWithOrder);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let editPayment = async (req, res) => {
  try {
    let { id } = req.params;
    let p = await Payment.findByPk(id, { include: [Order] });
    res.json(p);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let updatePayment = async (req, res) => {
  let { id } = req.params;
  try {
    let { order_id, payment_date, payment_amount, payment_method } = req.body;
    await Payment.update({ order_id, payment_date, payment_amount, payment_method }, { where: { id } });
    let p = await Payment.findByPk(id, { include: [Order] });
    res.json(p);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let deletePayment = async (req, res) => {
  try {
    let { id } = req.params;
    let result = await Payment.destroy({ where: { id } });
    res.json({ success: result > 0 });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

let verifyTransaction = async (req, res) => {
  const { reference } = req.params;
  const secretKey = process.env.PAYSTACK_SECRET_KEY;

  if (!secretKey) {
     return res.status(500).json({ status: false, message: 'Paystack secret key not configured' });
  }

  const options = {
    hostname: 'api.paystack.co',
    port: 443,
    path: `/transaction/verify/${reference}`,
    method: 'GET',
    headers: {
      Authorization: `Bearer ${secretKey}`
    }
  };

  const request = https.request(options, response => {
    let data = '';
    response.on('data', (chunk) => { data += chunk; });
    response.on('end', async () => {
      try {
        const result = JSON.parse(data);
        if (result.status && result.data.status === 'success') {
            res.json({ status: true, message: "Verification successful", data: result.data });
        } else {
            res.json({ status: false, message: "Verification failed", data: result.data });
        }
      } catch (e) {
         res.status(500).json({ status: false, message: "Error parsing Paystack response" });
      }
    });
  });

  request.on('error', error => {
    console.error(error);
    res.status(500).json({ error: error.message });
  });

  request.end();
};

module.exports = {
  getPayments,
  addPayment,
  savePayment,
  editPayment,
  updatePayment,
  deletePayment,
  verifyTransaction,
};
