const cajaService = require('../services/caja.service');

const abrirTurno = async (req, res) => {
    try {
        const id_usuario = req.usuario.id_usuario;

        const resultado = await cajaService.abrirTurno(req.body, id_usuario);

        res.status(201).json(resultado);
    } catch (error) {
        console.error('Error al abrir turno:', error);
        res.status(400).json({
            mensaje: error.message
        });
    }
};

const cerrarTurno = async (req, res) => {
    try {
        const { id } = req.params;
        const id_usuario = req.usuario.id_usuario;

        const resultado = await cajaService.cerrarTurno(id, req.body, id_usuario);

        res.json(resultado);
    } catch (error) {
        console.error('Error al cerrar turno:', error);
        res.status(400).json({
            mensaje: error.message
        });
    }
};

const listarTurnos = async (req, res) => {
    try {
        const turnos = await cajaService.listarTurnos();

        res.json(turnos);
    } catch (error) {
        console.error('Error al listar turnos:', error);
        res.status(500).json({
            mensaje: 'Error al listar turnos'
        });
    }
};

const obtenerTurnoAbierto = async (req, res) => {
    try {
        const id_usuario = req.usuario.id_usuario;

        const turno = await cajaService.obtenerTurnoAbierto(id_usuario);

        res.json({
            turno_abierto: turno
        });
    } catch (error) {
        console.error('Error al obtener turno abierto:', error);
        res.status(500).json({
            mensaje: 'Error al obtener turno abierto'
        });
    }
};

const registrarMovimientoCaja = async (req, res) => {
    try {
        const id_usuario = req.usuario.id_usuario;

        const resultado = await cajaService.registrarMovimientoCaja(
            req.body,
            id_usuario
        );

        res.status(201).json(resultado);
    } catch (error) {
        console.error('Error al registrar movimiento:', error);
        res.status(400).json({
            mensaje: error.message
        });
    }
};

const listarMovimientosCaja = async (req, res) => {
    try {
        const { id_turno } = req.params;

        const movimientos = await cajaService.listarMovimientosCaja(id_turno);

        res.json(movimientos);
    } catch (error) {
        console.error('Error al listar movimientos:', error);
        res.status(400).json({
            mensaje: error.message
        });
    }
};

const resumenCaja = async (req, res) => {
    try {
        const { id_turno } = req.params;

        const resumen = await cajaService.calcularResumenCaja(id_turno);

        res.json(resumen);
    } catch (error) {
        console.error('Error al calcular resumen:', error);
        res.status(400).json({
            mensaje: error.message
        });
    }
};

module.exports = {
    abrirTurno,
    cerrarTurno,
    listarTurnos,
    obtenerTurnoAbierto,
    registrarMovimientoCaja,
    listarMovimientosCaja,
    resumenCaja
};