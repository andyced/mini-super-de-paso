const express = require('express');
const router = express.Router();

const {
    listarCompras,
    obtenerCompraPorId,
    registrarCompra
} = require('../controllers/compras.controller');

const verificarToken = require('../middleware/auth.middleware');
const verificarRol = require('../middleware/roles.middleware');

// Listar compras
router.get(
    '/',
    verificarToken,
    verificarRol('Administrador', 'Contador'),
    listarCompras
);

// Obtener compra por ID
router.get(
    '/:id',
    verificarToken,
    verificarRol('Administrador', 'Contador'),
    obtenerCompraPorId
);

// Registrar compra
router.post(
    '/',
    verificarToken,
    verificarRol('Administrador'),
    registrarCompra
);

module.exports = router;