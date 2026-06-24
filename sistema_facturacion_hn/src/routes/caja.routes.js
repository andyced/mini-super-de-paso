const express = require('express');
const cajaController = require('../controllers/caja.controller');
const verificarToken = require('../middleware/auth.middleware');
const verificarRol = require('../middleware/roles.middleware');

const router = express.Router();

router.get(
    '/',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.listarTurnos
);

router.get(
    '/abierto',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.obtenerTurnoAbierto
);

router.post(
    '/abrir',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.abrirTurno
);

router.put(
    '/cerrar/:id',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.cerrarTurno
);

router.post(
    '/movimiento',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.registrarMovimientoCaja
);

router.get(
    '/movimientos/:id_turno',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.listarMovimientosCaja
);

router.get(
    '/resumen/:id_turno',
    verificarToken,
    verificarRol(['Administrador', 'Cajero']),
    cajaController.resumenCaja
);

module.exports = router;