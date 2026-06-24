const db = require('../config/db');

const obtenerResumenDashboard = async () => {
    const [ventasHoy] = await db.query(`
        SELECT 
            COALESCE(SUM(total), 0) AS total_ventas_hoy,
            COUNT(*) AS cantidad_ventas_hoy
        FROM ventas
        WHERE DATE(fecha) = CURDATE()
    `);

    const [comprasHoy] = await db.query(`
        SELECT 
            COALESCE(SUM(total), 0) AS total_compras_hoy,
            COUNT(*) AS cantidad_compras_hoy
        FROM compras
        WHERE DATE(fecha) = CURDATE()
    `);

    const [facturasEmitidas] = await db.query(`
        SELECT COUNT(*) AS facturas_emitidas
        FROM facturas
    `);

    const [stockBajo] = await db.query(`
        SELECT COUNT(*) AS productos_stock_bajo
        FROM inventario
        WHERE stock_actual <= 5
    `);

    const [turnosAbiertos] = await db.query(`
        SELECT COUNT(*) AS turnos_abiertos
        FROM turnos
        WHERE estado = 'abierto'
    `);

    return {
        ventas_hoy: {
            total: Number(ventasHoy[0].total_ventas_hoy),
            cantidad: ventasHoy[0].cantidad_ventas_hoy
        },
        compras_hoy: {
            total: Number(comprasHoy[0].total_compras_hoy),
            cantidad: comprasHoy[0].cantidad_compras_hoy
        },
        facturas_emitidas: facturasEmitidas[0].facturas_emitidas,
        productos_stock_bajo: stockBajo[0].productos_stock_bajo,
        turnos_abiertos: turnosAbiertos[0].turnos_abiertos
    };
};

const obtenerProductosMasVendidos = async () => {
    const [rows] = await db.query(`
        SELECT
            p.id_producto,
            p.codigo,
            p.nombre,
            SUM(dv.cantidad) AS cantidad_vendida,
            SUM(dv.total) AS total_vendido
        FROM detalle_venta dv
        INNER JOIN productos p ON dv.id_producto = p.id_producto
        INNER JOIN ventas v ON dv.id_venta = v.id_venta
        WHERE v.estado = 'activa'
        GROUP BY p.id_producto, p.codigo, p.nombre
        ORDER BY cantidad_vendida DESC
        LIMIT 5
    `);

    return rows;
};

const obtenerUltimasVentas = async () => {
    const [rows] = await db.query(`
        SELECT
            v.id_venta,
            v.fecha,
            v.total,
            c.nombre AS cliente,
            u.nombre AS usuario
        FROM ventas v
        LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
        INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
        ORDER BY v.fecha DESC
        LIMIT 5
    `);

    return rows;
};

const obtenerProductosStockBajo = async () => {
    const [rows] = await db.query(`
        SELECT
            p.id_producto,
            p.codigo,
            p.nombre,
            i.stock_actual
        FROM inventario i
        INNER JOIN productos p ON i.id_producto = p.id_producto
        WHERE i.stock_actual <= 5
        ORDER BY i.stock_actual ASC
        LIMIT 10
    `);

    return rows;
};

module.exports = {
    obtenerResumenDashboard,
    obtenerProductosMasVendidos,
    obtenerUltimasVentas,
    obtenerProductosStockBajo
};