const pool = require("../config/db");

const obtenerProductos = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT 
        p.id_producto,
        p.id_familia,
        p.codigo,
        p.nombre,
        p.descripcion,
        p.costo,
        p.precio_venta,
        p.tipo_isv,
        p.aplica_isv,
        p.estado,
        p.imagen_url,
        f.nombre AS familia
      FROM productos p
      INNER JOIN familias f ON p.id_familia = f.id_familia
      ORDER BY p.id_producto DESC
    `);

    res.json(rows);
  } catch (error) {
    res.status(500).json({ mensaje: error.message });
  }
};

const obtenerProductoPorId = async (req, res) => {
  try {
    const { id } = req.params;

    const [rows] = await pool.query(
      "SELECT * FROM productos WHERE id_producto = ?",
      [id],
    );

    if (rows.length === 0) {
      return res.status(404).json({ mensaje: "Producto no encontrado" });
    }

    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ mensaje: error.message });
  }
};

const crearProducto = async (req, res) => {
  try {
    const {
      id_familia = 1,
      codigo,
      nombre,
      descripcion,
      costo = 0,
      precio_venta,
      aplica_isv = 1,
      tipo_isv,
      estado = "activo",
      imagen_url = null,
    } = req.body;

    const tipoIsvFinal = aplica_isv == 1 ? tipo_isv || "15" : "0";

    const [result] = await pool.query(
      `
      INSERT INTO productos 
      (id_familia, codigo, nombre, descripcion, costo, precio_venta, aplica_isv, tipo_isv, estado, imagen_url)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      [
        id_familia,
        codigo,
        nombre,
        descripcion,
        costo,
        precio_venta,
        aplica_isv,
        tipoIsvFinal,
        estado,
        imagen_url,
      ],
    );

    res.status(201).json({
      mensaje: "Producto creado correctamente",
      id_producto: result.insertId,
    });
  } catch (error) {
    res.status(500).json({ mensaje: error.message });
  }
};

const actualizarProducto = async (req, res) => {
  try {
    const { id } = req.params;

    const {
      id_familia = 1,
      codigo,
      nombre,
      descripcion,
      costo = 0,
      precio_venta,
      aplica_isv = 1,
      tipo_isv,
      estado = "activo",
      imagen_url = null,
    } = req.body;

    const tipoIsvFinal = aplica_isv == 1 ? tipo_isv || "15" : "0";

    const [result] = await pool.query(
      `
      UPDATE productos
      SET id_familia = ?,
          codigo = ?,
          nombre = ?,
          descripcion = ?,
          costo = ?,
          precio_venta = ?,
          aplica_isv = ?,
          tipo_isv = ?,
          estado = ?,
          imagen_url = ?
      WHERE id_producto = ?
      `,
      [
        id_familia,
        codigo,
        nombre,
        descripcion,
        costo,
        precio_venta,
        aplica_isv,
        tipoIsvFinal,
        estado,
        imagen_url,
        id,
      ],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ mensaje: "Producto no encontrado" });
    }

    res.json({ mensaje: "Producto actualizado correctamente" });
  } catch (error) {
    res.status(500).json({ mensaje: error.message });
  }
};

const eliminarProducto = async (req, res) => {
  try {
    const { id } = req.params;

    const [result] = await pool.query(
      "UPDATE productos SET estado = 'inactivo' WHERE id_producto = ?",
      [id],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ mensaje: "Producto no encontrado" });
    }

    res.json({ mensaje: "Producto desactivado correctamente" });
  } catch (error) {
    res.status(500).json({ mensaje: error.message });
  }
};

module.exports = {
  obtenerProductos,
  obtenerProductoPorId,
  crearProducto,
  actualizarProducto,
  eliminarProducto,
};
