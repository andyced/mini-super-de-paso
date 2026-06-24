const express = require('express');
const dashboardController = require('../controllers/dashboard.controller');
const verificarToken = require('../middleware/auth.middleware');
const verificarRol = require('../middleware/roles.middleware');

const router = express.Router();

router.get(
    '/resumen',
    verificarToken,
    verificarRol(['Administrador', 'Cajero', 'Contador']),
    dashboardController.resumen
);

router.get(
    '/productos-mas-vendidos',
    verificarToken,
    verificarRol(['Administrador', 'Cajero', 'Contador']),
    dashboardController.productosMasVendidos
);

router.get(
    '/ultimas-ventas',
    verificarToken,
    verificarRol(['Administrador', 'Cajero', 'Contador']),
    dashboardController.ultimasVentas
);

router.get(
    '/stock-bajo',
    verificarToken,
    verificarRol(['Administrador', 'Cajero', 'Contador']),
    dashboardController.productosStockBajo
);

module.exports = router;