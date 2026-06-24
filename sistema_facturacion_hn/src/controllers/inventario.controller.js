const db = require('../config/db');

// GET /api/inventario
const listarInventario = async (req, res) => {
  try {
    const [rows] = await db.query(`
      SELECT 
        i.id_inventario,
        i.id_producto,
        p.codigo,
        p.nombre AS producto,
        p.precio_venta,
        i.stock_actual,
        i.stock_minimo,
        i.stock_sugerido,
        i.ultima_actualizacion
      FROM inventario i
      INNER JOIN productos p ON i.id_producto = p.id_producto
      ORDER BY p.nombre ASC
    `);

    res.json(rows);
  } catch (error) {
    console.error('Error al listar inventario:', error);
    res.status(500).json({ mensaje: 'Error al listar inventario' });
  }
};

// GET /api/inventario/:id
const obtenerInventarioPorProducto = async (req, res) => {
  try {
    const { id } = req.params;

    const [rows] = await db.query(`
      SELECT 
        i.id_inventario,
        i.id_producto,
        p.codigo,
        p.nombre AS producto,
        p.precio_venta,
        i.stock_actual,
        i.stock_minimo,
        i.stock_sugerido,
        i.ultima_actualizacion
      FROM inventario i
      INNER JOIN productos p ON i.id_producto = p.id_producto
      WHERE i.id_producto = ?
    `, [id]);

    if (rows.length === 0) {
      return res.status(404).json({
        mensaje: 'Inventario no encontrado para este producto'
      });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Error al obtener inventario:', error);
    res.status(500).json({ mensaje: 'Error al obtener inventario' });
  }
};

// POST /api/inventario/entrada
const registrarEntrada = async (req, res) => {
  const connection = await db.getConnection();

  try {
    const { id_producto, cantidad, motivo } = req.body;
    const id_usuario = req.usuario.id_usuario;

    if (!id_producto || !cantidad || cantidad <= 0) {
      return res.status(400).json({
        mensaje: 'Producto y cantidad valida son obligatorios'
      });
    }

    await connection.beginTransaction();

    const [producto] = await connection.query(
      'SELECT * FROM productos WHERE id_producto = ?',
      [id_producto]
    );

    if (producto.length === 0) {
      await connection.rollback();
      return res.status(404).json({ mensaje: 'Producto no encontrado' });
    }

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
      motivo || 'Entrada manual'
    ]);

    await connection.commit();

    res.status(201).json({
      mensaje: 'Entrada de inventario registrada correctamente'
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error al registrar entrada:', error);
    res.status(500).json({
      mensaje: 'Error al registrar entrada de inventario'
    });
  } finally {
    connection.release();
  }
};

// POST /api/inventario/salida
const registrarSalida = async (req, res) => {
  const connection = await db.getConnection();

  try {
    const { id_producto, cantidad, motivo } = req.body;
    const id_usuario = req.usuario.id_usuario;

    if (!id_producto || !cantidad || cantidad <= 0) {
      return res.status(400).json({
        mensaje: 'Producto y cantidad valida son obligatorios'
      });
    }

    await connection.beginTransaction();

    const [inventario] = await connection.query(
      'SELECT * FROM inventario WHERE id_producto = ?',
      [id_producto]
    );

    if (inventario.length === 0) {
      await connection.rollback();
      return res.status(404).json({
        mensaje: 'No existe inventario para este producto'
      });
    }

    if (inventario[0].stock_actual < cantidad) {
      await connection.rollback();
      return res.status(400).json({
        mensaje: 'Stock insuficiente'
      });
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
      motivo || 'Salida manual'
    ]);

    await connection.commit();

    res.json({
      mensaje: 'Salida de inventario registrada correctamente'
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error al registrar salida:', error);
    res.status(500).json({
      mensaje: 'Error al registrar salida de inventario'
    });
  } finally {
    connection.release();
  }
};

module.exports = {
  listarInventario,
  obtenerInventarioPorProducto,
  registrarEntrada,
  registrarSalida
};