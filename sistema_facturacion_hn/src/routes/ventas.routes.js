const express = require("express");
const router = express.Router();

const {
  listarVentas,
  obtenerVentaPorId,
  registrarVenta,
} = require("../controllers/ventas.controller");

const verificarToken = require("../middleware/auth.middleware");
const verificarRol = require("../middleware/roles.middleware");

router.get(
  "/",
  verificarToken,
  verificarRol("Administrador", "Cajero"),
  listarVentas,
);

router.get(
  "/:id",
  verificarToken,
  verificarRol("Administrador", "Cajero"),
  obtenerVentaPorId,
);

router.post(
  "/",
  verificarToken,
  verificarRol("Administrador", "Cajero"),
  registrarVenta,
);

module.exports = router;
