const express = require("express");
const reportesController = require("../controllers/reportes.controller");
const verificarToken = require("../middleware/auth.middleware");
const verificarRol = require("../middleware/roles.middleware");

const router = express.Router();

router.get(
  "/ventas",
  verificarToken,
  verificarRol(["Administrador", "Contador"]),
  reportesController.ventas,
);

router.get(
  "/compras",
  verificarToken,
  verificarRol(["Administrador", "Contador"]),
  reportesController.compras,
);

router.get(
  "/inventario",
  verificarToken,
  verificarRol(["Administrador", "Cajero", "Contador"]),
  reportesController.inventario,
);

router.get(
  "/facturas",
  verificarToken,
  verificarRol(["Administrador", "Contador"]),
  reportesController.facturas,
);

module.exports = router;
