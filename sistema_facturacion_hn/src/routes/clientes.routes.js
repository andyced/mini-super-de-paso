const express = require("express");
const router = express.Router();

const clientesController = require("../controllers/clientes.controller");
const verificarToken = require("../middleware/auth.middleware");

router.get("/", verificarToken, clientesController.listarClientes);

module.exports = router;
