const express = require('express');
const router = express.Router();

const {
  listarInventario,
  obtenerInventarioPorProducto,
  registrarEntrada,
  registrarSalida
} = require('../controllers/inventario.controller');

const verificarToken = require('../middleware/auth.middleware');
const verificarRol = require('../middleware/roles.middleware');

// Todas las rutas requieren token
router.get('/', verificarToken, listarInventario);

router.get('/:id', verificarToken, obtenerInventarioPorProducto);

// Solo Administrador puede hacer entradas y salidas manuales
router.post(
  '/entrada',
  verificarToken,
  verificarRol('Administrador'),
  registrarEntrada
);

router.post(
  '/salida',
  verificarToken,
  verificarRol('Administrador'),
  registrarSalida
);

module.exports = router;