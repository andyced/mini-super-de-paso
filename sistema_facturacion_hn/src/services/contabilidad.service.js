const db = require('../config/db');

const obtenerConfiguracionContable = async (connection) => {
    const [config] = await connection.query(`
        SELECT *
        FROM configuracion_contable
        WHERE activo = 1
        LIMIT 1
    `);

    if (config.length === 0) {
        throw new Error('No existe configuracion contable activa');
    }

    return config[0];
};

const crearAsiento = async (connection, datosAsiento) => {
    const {
        descripcion,
        referencia,
        detalles
    } = datosAsiento;

    if (!detalles || !Array.isArray(detalles) || detalles.length === 0) {
        throw new Error('El asiento debe tener detalle');
    }

    const totalDebe = detalles.reduce((sum, item) => sum + Number(item.debe || 0), 0);
    const totalHaber = detalles.reduce((sum, item) => sum + Number(item.haber || 0), 0);

    if (Number(totalDebe.toFixed(2)) !== Number(totalHaber.toFixed(2))) {
        throw new Error('El asiento contable no cuadra');
    }

    const [resultadoAsiento] = await connection.query(`
        INSERT INTO asientos_contables
        (fecha, descripcion, referencia, total_debe, total_haber)
        VALUES (NOW(), ?, ?, ?, ?)
    `, [
        descripcion,
        referencia,
        totalDebe,
        totalHaber
    ]);

    const id_asiento = resultadoAsiento.insertId;

    for (const item of detalles) {
        await connection.query(`
            INSERT INTO detalle_asiento
            (id_asiento, id_cuenta, debe, haber)
            VALUES (?, ?, ?, ?)
        `, [
            id_asiento,
            item.id_cuenta,
            item.debe || 0,
            item.haber || 0
        ]);
    }

    return id_asiento;
};

const generarAsientoVenta = async (connection, venta) => {
    const config = await obtenerConfiguracionContable(connection);

    const total = Number(venta.total);
    const subtotal = Number(venta.subtotal);
    const isv = Number(venta.isv);

    const id_asiento = await crearAsiento(connection, {
        descripcion: `Asiento automatico por venta #${venta.id_venta}`,
        referencia: `VENTA-${venta.id_venta}`,
        detalles: [
            {
                id_cuenta: config.id_cuenta_caja,
                debe: total,
                haber: 0
            },
            {
                id_cuenta: config.id_cuenta_ventas,
                debe: 0,
                haber: subtotal
            },
            {
                id_cuenta: config.id_cuenta_isv_por_pagar,
                debe: 0,
                haber: isv
            }
        ]
    });

    return id_asiento;
};

const generarAsientoCompra = async (connection, compra) => {
    const config = await obtenerConfiguracionContable(connection);

    const total = Number(compra.total);
    const subtotal = Number(compra.subtotal);
    const isv = Number(compra.isv);

    const id_asiento = await crearAsiento(connection, {
        descripcion: `Asiento automatico por compra #${compra.id_compra}`,
        referencia: `COMPRA-${compra.id_compra}`,
        detalles: [
            {
                id_cuenta: config.id_cuenta_inventario,
                debe: subtotal,
                haber: 0
            },
            {
                id_cuenta: config.id_cuenta_isv_credito,
                debe: isv,
                haber: 0
            },
            {
                id_cuenta: config.id_cuenta_proveedores,
                debe: 0,
                haber: total
            }
        ]
    });

    return id_asiento;
};

module.exports = {
    obtenerConfiguracionContable,
    crearAsiento,
    generarAsientoVenta,
    generarAsientoCompra
};