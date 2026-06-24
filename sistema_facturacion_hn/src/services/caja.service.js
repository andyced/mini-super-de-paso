const db = require('../config/db');

const obtenerTurnoAbierto = async (id_usuario) => {
    const [turnos] = await db.query(`
        SELECT *
        FROM turnos
        WHERE id_usuario = ?
        AND estado = 'abierto'
        ORDER BY fecha_apertura DESC
        LIMIT 1
    `, [id_usuario]);

    return turnos[0] || null;
};

const abrirTurno = async (datosTurno, id_usuario) => {
    const { monto_inicial = 0, observaciones = null } = datosTurno;

    const turnoAbierto = await obtenerTurnoAbierto(id_usuario);

    if (turnoAbierto) {
        throw new Error('El usuario ya tiene un turno abierto');
    }

    const [resultado] = await db.query(`
        INSERT INTO turnos
        (id_usuario, fecha_apertura, monto_inicial, estado, tipo_cierre, observaciones)
        VALUES (?, NOW(), ?, 'abierto', 'manual', ?)
    `, [id_usuario, monto_inicial, observaciones]);

    return {
        mensaje: 'Turno abierto correctamente',
        id_turno: resultado.insertId,
        monto_inicial
    };
};

const cerrarTurno = async (id_turno, datosCierre, id_usuario) => {
    const { monto_final, observaciones = null } = datosCierre;

    const connection = await db.getConnection();

    try {
        await connection.beginTransaction();

        const [turnos] = await connection.query(`
            SELECT *
            FROM turnos
            WHERE id_turno = ?
            AND id_usuario = ?
            AND estado = 'abierto'
        `, [id_turno, id_usuario]);

        if (turnos.length === 0) {
            throw new Error('Turno no encontrado o ya cerrado');
        }

        const turno = turnos[0];

        const [ventas] = await connection.query(`
            SELECT COALESCE(SUM(total), 0) AS total_ventas
            FROM ventas
            WHERE id_turno = ?
            AND estado = 'activa'
        `, [id_turno]);

        const totalVentas = Number(ventas[0].total_ventas);
        const montoEsperado = Number(turno.monto_inicial) + totalVentas;
        const diferencia = Number(monto_final) - montoEsperado;

        await connection.query(`
            UPDATE turnos
            SET fecha_cierre = NOW(),
                monto_final = ?,
                total_ventas = ?,
                diferencia = ?,
                estado = 'cerrado',
                observaciones = ?
            WHERE id_turno = ?
        `, [
            monto_final,
            totalVentas,
            diferencia,
            observaciones,
            id_turno
        ]);

        await connection.commit();

        return {
            mensaje: 'Turno cerrado correctamente',
            id_turno,
            monto_inicial: Number(turno.monto_inicial),
            total_ventas: totalVentas,
            monto_esperado: montoEsperado,
            monto_final: Number(monto_final),
            diferencia
        };

    } catch (error) {
        await connection.rollback();
        throw error;
    } finally {
        connection.release();
    }
};

const listarTurnos = async () => {
    const [rows] = await db.query(`
        SELECT
            t.*,
            u.nombre AS usuario
        FROM turnos t
        INNER JOIN usuarios u ON t.id_usuario = u.id_usuario
        ORDER BY t.fecha_apertura DESC
    `);

    return rows;
};
const registrarMovimientoCaja = async (datosMovimiento, id_usuario) => {
    const {
        id_turno,
        tipo,
        concepto,
        monto
    } = datosMovimiento;

    if (!id_turno) throw new Error('El turno es obligatorio');
    if (!tipo) throw new Error('El tipo de movimiento es obligatorio');
    if (!concepto) throw new Error('El concepto es obligatorio');
    if (!monto || monto <= 0) throw new Error('El monto debe ser mayor a cero');

    if (!['ingreso', 'egreso'].includes(tipo)) {
        throw new Error('El tipo debe ser ingreso o egreso');
    }

    const [turnos] = await db.query(`
        SELECT *
        FROM turnos
        WHERE id_turno = ?
        AND estado = 'abierto'
    `, [id_turno]);

    if (turnos.length === 0) {
        throw new Error('El turno no existe o ya está cerrado');
    }

    const [resultado] = await db.query(`
        INSERT INTO caja_movimientos
        (id_turno, id_usuario, tipo, concepto, monto, fecha)
        VALUES (?, ?, ?, ?, ?, NOW())
    `, [
        id_turno,
        id_usuario,
        tipo,
        concepto,
        monto
    ]);

    return {
        mensaje: 'Movimiento de caja registrado correctamente',
        id_movimiento: resultado.insertId,
        id_turno,
        tipo,
        concepto,
        monto
    };
};

const listarMovimientosCaja = async (id_turno) => {
    const [movimientos] = await db.query(`
        SELECT
            cm.*,
            u.nombre AS usuario
        FROM caja_movimientos cm
        INNER JOIN usuarios u ON cm.id_usuario = u.id_usuario
        WHERE cm.id_turno = ?
        ORDER BY cm.fecha DESC
    `, [id_turno]);

    return movimientos;
};

const calcularResumenCaja = async (id_turno) => {
    const [turnos] = await db.query(`
        SELECT *
        FROM turnos
        WHERE id_turno = ?
    `, [id_turno]);

    if (turnos.length === 0) {
        throw new Error('Turno no encontrado');
    }

    const turno = turnos[0];

    const [ventas] = await db.query(`
        SELECT COALESCE(SUM(total), 0) AS total_ventas
        FROM ventas
        WHERE id_turno = ?
        AND estado = 'activa'
    `, [id_turno]);

    const [ingresos] = await db.query(`
        SELECT COALESCE(SUM(monto), 0) AS total_ingresos
        FROM caja_movimientos
        WHERE id_turno = ?
        AND tipo = 'ingreso'
    `, [id_turno]);

    const [egresos] = await db.query(`
        SELECT COALESCE(SUM(monto), 0) AS total_egresos
        FROM caja_movimientos
        WHERE id_turno = ?
        AND tipo = 'egreso'
    `, [id_turno]);

    const montoInicial = Number(turno.monto_inicial);
    const totalVentas = Number(ventas[0].total_ventas);
    const totalIngresos = Number(ingresos[0].total_ingresos);
    const totalEgresos = Number(egresos[0].total_egresos);

    const efectivoEsperado = montoInicial + totalVentas + totalIngresos - totalEgresos;

    return {
        id_turno,
        monto_inicial: montoInicial,
        total_ventas: totalVentas,
        total_ingresos: totalIngresos,
        total_egresos: totalEgresos,
        efectivo_esperado: efectivoEsperado
    };
};
module.exports = {
    obtenerTurnoAbierto,
    abrirTurno,
    cerrarTurno,
    listarTurnos,
    registrarMovimientoCaja,
    listarMovimientosCaja,
    calcularResumenCaja
};

