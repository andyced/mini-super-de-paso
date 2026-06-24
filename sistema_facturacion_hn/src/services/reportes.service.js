const db = require("../config/db");

const normalizarFechas = (fecha_inicio, fecha_fin) => {
  const inicio = fecha_inicio || "2000-01-01";
  const fin = fecha_fin || "2999-12-31";
  return { inicio, fin };
};

const reporteVentas = async (fecha_inicio, fecha_fin) => {
  const { inicio, fin } = normalizarFechas(fecha_inicio, fecha_fin);

  const [rows] = await db.query(
    `
    SELECT
      v.id_venta,
      v.fecha,
      c.nombre AS cliente,
      u.nombre AS usuario,
      v.subtotal,
      v.isv,
      v.descuento,
      v.total,
      v.estado
    FROM ventas v
    LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
    INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
    WHERE DATE(v.fecha) BETWEEN ? AND ?
    ORDER BY v.fecha DESC
    `,
    [inicio, fin],
  );

  return rows;
};

const reporteCompras = async (fecha_inicio, fecha_fin) => {
  const { inicio, fin } = normalizarFechas(fecha_inicio, fecha_fin);

  const [rows] = await db.query(
    `
    SELECT
      c.id_compra,
      c.fecha,
      p.nombre AS proveedor,
      u.nombre AS usuario,
      c.subtotal,
      c.isv,
      0 AS descuento,
      c.total,
      'activa' AS estado
    FROM compras c
    INNER JOIN proveedores p ON c.id_proveedor = p.id_proveedor
    INNER JOIN usuarios u ON c.id_usuario = u.id_usuario
    WHERE DATE(c.fecha) BETWEEN ? AND ?
    ORDER BY c.fecha DESC
    `,
    [inicio, fin],
  );

  return rows;
};

const reporteInventario = async () => {
  const [rows] = await db.query(`
    SELECT
      p.id_producto,
      p.codigo,
      p.nombre,
      p.precio_venta,
      i.stock_actual,
      CASE
        WHEN i.stock_actual <= 5 THEN 'Stock bajo'
        WHEN i.stock_actual >= 50 THEN 'Stock alto'
        ELSE 'Normal'
      END AS estado_stock
    FROM inventario i
    INNER JOIN productos p ON i.id_producto = p.id_producto
    ORDER BY p.nombre ASC
  `);

  return rows;
};

const reporteFacturas = async (fecha_inicio, fecha_fin) => {
  const { inicio, fin } = normalizarFechas(fecha_inicio, fecha_fin);

  const [rows] = await db.query(
    `
    SELECT
      id_factura,
      numero_factura,
      nombre_cliente,
      rtn_cliente,
      nombre_empresa,
      rtn_empresa,
      cai,
      fecha_emision,
      fecha_limite_emision,
      rango_autorizado,
      subtotal,
      isv,
      descuento,
      total,
      estado
    FROM facturas
    WHERE DATE(fecha_emision) BETWEEN ? AND ?
    ORDER BY fecha_emision DESC
    `,
    [inicio, fin],
  );

  return rows;
};

module.exports = {
  reporteVentas,
  reporteCompras,
  reporteInventario,
  reporteFacturas,
};
