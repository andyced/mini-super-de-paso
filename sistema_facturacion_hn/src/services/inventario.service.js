const entradaInventario = async (connection, datos) => {
    const {
        id_producto,
        cantidad,
        id_usuario,
        motivo
    } = datos;

    const [inventario] = await connection.query(
        'SELECT * FROM inventario WHERE id_producto = ?',
        [id_producto]
    );

    if (inventario.length === 0) {
        await connection.query(`
            INSERT INTO inventario
            (id_producto, stock_actual, stock_minimo, stock_sugerido, ultima_actualizacion)
            VALUES (?, ?, 0, 0, NOW())
        `, [id_producto, cantidad]);
    } else {
        await connection.query(`
            UPDATE inventario
            SET stock_actual = stock_actual + ?,
                ultima_actualizacion = NOW()
            WHERE id_producto = ?
        `, [cantidad, id_producto]);
    }

    await connection.query(`
        INSERT INTO movimientos_inventario
        (id_producto, id_usuario, tipo, cantidad, motivo, fecha)
        VALUES (?, ?, 'entrada', ?, ?, NOW())
    `, [
        id_producto,
        id_usuario,
        cantidad,
        motivo || 'Entrada de inventario'
    ]);
};

const salidaInventario = async (connection, datos) => {
    const {
        id_producto,
        cantidad,
        id_usuario,
        motivo
    } = datos;

    const [inventario] = await connection.query(
        'SELECT * FROM inventario WHERE id_producto = ?',
        [id_producto]
    );

    if (inventario.length === 0) {
        throw new Error('No existe inventario para este producto');
    }

    if (inventario[0].stock_actual < cantidad) {
        throw new Error('Stock insuficiente');
    }

    await connection.query(`
        UPDATE inventario
        SET stock_actual = stock_actual - ?,
            ultima_actualizacion = NOW()
        WHERE id_producto = ?
    `, [cantidad, id_producto]);

    await connection.query(`
        INSERT INTO movimientos_inventario
        (id_producto, id_usuario, tipo, cantidad, motivo, fecha)
        VALUES (?, ?, 'salida', ?, ?, NOW())
    `, [
        id_producto,
        id_usuario,
        cantidad,
        motivo || 'Salida de inventario'
    ]);
};

const ajusteInventario = async (connection, datos) => {
    const {
        id_producto,
        cantidad,
        id_usuario,
        motivo
    } = datos;

    await connection.query(`
        UPDATE inventario
        SET stock_actual = ?,
            ultima_actualizacion = NOW()
        WHERE id_producto = ?
    `, [cantidad, id_producto]);

    await connection.query(`
        INSERT INTO movimientos_inventario
        (id_producto, id_usuario, tipo, cantidad, motivo, fecha)
        VALUES (?, ?, 'ajuste', ?, ?, NOW())
    `, [
        id_producto,
        id_usuario,
        cantidad,
        motivo || 'Ajuste de inventario'
    ]);
};

module.exports = {
    entradaInventario,
    salidaInventario,
    ajusteInventario
};