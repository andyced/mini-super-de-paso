const db = require("../config/db");
const inventarioService = require("./inventario.service");
const contabilidadService = require("./contabilidad.service");
const { validarCompra } = require("../validators/compras.validator");

const registrarCompra = async (datosCompra, id_usuario) => {
  validarCompra(datosCompra);
  const connection = await db.getConnection();

  try {
    if (!datosCompra) {
      throw new Error("No se recibieron datos de la compra");
    }

    const { id_proveedor, productos } = datosCompra;

    if (!id_proveedor) throw new Error("El proveedor es obligatorio");

    if (!productos || !Array.isArray(productos) || productos.length === 0) {
      throw new Error("Debe agregar al menos un producto");
    }

    await connection.beginTransaction();

    const [proveedor] = await connection.query(
      "SELECT * FROM proveedores WHERE id_proveedor = ?",
      [id_proveedor],
    );

    if (proveedor.length === 0) {
      throw new Error("Proveedor no encontrado");
    }

    let subtotalCompra = 0;
    let isvCompra = 0;

    for (const item of productos) {
      if (!item.id_producto || !item.cantidad || !item.costo_unitario) {
        throw new Error(
          "Cada producto debe tener id_producto, cantidad y costo_unitario",
        );
      }

      const [producto] = await connection.query(
        'SELECT * FROM productos WHERE id_producto = ? AND estado = "activo"',
        [item.id_producto],
      );

      if (producto.length === 0) {
        throw new Error(
          `Producto con ID ${item.id_producto} no encontrado o inactivo`,
        );
      }

      const subtotalDetalle =
        Number(item.cantidad) * Number(item.costo_unitario);
      const isvDetalle = producto[0].aplica_isv ? subtotalDetalle * 0.15 : 0;

      subtotalCompra += subtotalDetalle;
      isvCompra += isvDetalle;
    }

    const totalCompra = subtotalCompra + isvCompra;

    const [resultadoCompra] = await connection.query(
      `
            INSERT INTO compras
            (id_proveedor, id_usuario, fecha, subtotal, isv, total)
            VALUES (?, ?, NOW(), ?, ?, ?)
        `,
      [id_proveedor, id_usuario, subtotalCompra, isvCompra, totalCompra],
    );

    const id_compra = resultadoCompra.insertId;

    for (const item of productos) {
      const subtotalDetalle =
        Number(item.cantidad) * Number(item.costo_unitario);

      await connection.query(
        `
                INSERT INTO detalle_compra
                (id_compra, id_producto, cantidad, costo_unitario, subtotal)
                VALUES (?, ?, ?, ?, ?)
            `,
        [
          id_compra,
          item.id_producto,
          item.cantidad,
          item.costo_unitario,
          subtotalDetalle,
        ],
      );

      await inventarioService.entradaInventario(connection, {
        id_producto: item.id_producto,
        cantidad: item.cantidad,
        id_usuario,
        motivo: `Compra #${id_compra}`,
      });
    }

    await contabilidadService.generarAsientoCompra(connection, {
      id_compra,
      subtotal: subtotalCompra,
      isv: isvCompra,
      total: totalCompra,
    });

    await connection.commit();

    return {
      mensaje: "Compra registrada correctamente",
      id_compra,
      subtotal: subtotalCompra,
      isv: isvCompra,
      total: totalCompra,
    };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

const listarCompras = async () => {
  const [rows] = await db.query(`
        SELECT
            c.id_compra,
            c.fecha,
            c.subtotal,
            c.isv,
            c.total,
            p.nombre AS proveedor,
            u.nombre AS usuario
        FROM compras c
        INNER JOIN proveedores p ON c.id_proveedor = p.id_proveedor
        INNER JOIN usuarios u ON c.id_usuario = u.id_usuario
        ORDER BY c.fecha DESC
    `);

  return rows;
};

const obtenerCompraPorId = async (id_compra) => {
  const [compra] = await db.query(
    `
        SELECT
            c.id_compra,
            c.fecha,
            c.subtotal,
            c.isv,
            c.total,
            p.nombre AS proveedor,
            u.nombre AS usuario
        FROM compras c
        INNER JOIN proveedores p ON c.id_proveedor = p.id_proveedor
        INNER JOIN usuarios u ON c.id_usuario = u.id_usuario
        WHERE c.id_compra = ?
    `,
    [id_compra],
  );

  if (compra.length === 0) {
    throw new Error("Compra no encontrada");
  }

  const [detalle] = await db.query(
    `
        SELECT
            dc.id_detalle_compra,
            dc.id_producto,
            pr.codigo,
            pr.nombre AS producto,
            dc.cantidad,
            dc.costo_unitario,
            dc.subtotal
        FROM detalle_compra dc
        INNER JOIN productos pr ON dc.id_producto = pr.id_producto
        WHERE dc.id_compra = ?
    `,
    [id_compra],
  );

  return {
    ...compra[0],
    detalle,
  };
};

module.exports = {
  registrarCompra,
  listarCompras,
  obtenerCompraPorId,
};
