require('dotenv').config();
const express = require("express");
const fileUpload = require("express-fileupload");
const bodyParser = require("body-parser");
const cors = require("cors");
const adminRoute = require("./routes/admin.route");
const clientRoute = require("./routes/client.route");
const path = require("path");
const app = express();

app.use(cors()); // Enable CORS for all origins
//body parser
app.use("/api/uploads", express.static("uploads"));
app.use(bodyParser.urlencoded({ extended: true }));
app.use(express.json());

//file upload
app.use(
  fileUpload({
    useTempFiles: true,
    tempFileDir: "./tmp/",
  })
);
app.use((req, res, next) => {
  console.log(`${req.method}: ${req.url}`);
  next();
});
//admin route
app.use("/api/admin", adminRoute);
app.use("/api", clientRoute);

// Serve static files from the frontend build
app.use(express.static(path.join(__dirname, "../frontend/dist")));

// SPA fallback - serve index.html for all other GET requests
app.get("*", (req, res) => {
  res.sendFile(path.join(__dirname, "../frontend/dist", "index.html"));
});

const PORT = process.env.PORT || 3021;
app.listen(PORT, ()=> {
  console.log(`Server listen at PORT:${PORT}\nhttp://localhost:${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
});
