const express = require('express');
const router = express.Router();

const verificarToken = require('../middleware/auth.middleware');
const verificarRol = require('../middleware/roles.middleware');

const {
    obtenerProductos,
    obtenerProductoPorId,
    crearProducto,
    actualizarProducto,
    eliminarProducto
} = require('../controllers/productos.controller');

router.get('/', verificarToken, obtenerProductos);
router.get('/:id', verificarToken, obtenerProductoPorId);

router.post(
    '/',
    verificarToken,
    verificarRol('Administrador'),
    crearProducto
);

router.put(
    '/:id',
    verificarToken,
    verificarRol('Administrador'),
    actualizarProducto
);

router.delete(
    '/:id',
    verificarToken,
    verificarRol('Administrador'),
    eliminarProducto
);

module.exports = router;