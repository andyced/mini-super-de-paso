const express = require("express");
const router = express.Router();

const {
  anularFactura,
  generarPdfFactura,
} = require("../controllers/facturacion.controller");

const verificarToken = require("../middleware/auth.middleware");
const verificarRol = require("../middleware/roles.middleware");

router.get(
  "/pdf/:id_venta",
  verificarToken,
  verificarRol("Administrador", "Cajero", "Contador"),
  generarPdfFactura,
);

router.post(
  "/anular/:id_venta",
  verificarToken,
  verificarRol("Administrador", "Cajero"),
  anularFactura,
);

module.exports = router;
