const { validarVenta } = require("../validators/ventas.validator");
const db = require("../config/db");
const inventarioService = require("./inventario.service");
const facturacionService = require("./facturacion.service");
const contabilidadService = require("./contabilidad.service");

const registrarVenta = async (datosVenta, id_usuario) => {
  validarVenta(datosVenta);
  const connection = await db.getConnection();

  try {
    const {
      id_cliente,
      id_turno,
      id_metodo_pago,
      productos,
      rtn_cliente_factura = null,
      descuento = 0,
      origen_venta = "web",
    } = datosVenta;

    if (!id_turno) throw new Error("El turno es obligatorio");
    if (!id_metodo_pago) throw new Error("El metodo de pago es obligatorio");
    if (!productos || !Array.isArray(productos) || productos.length === 0) {
      throw new Error("Debe agregar al menos un producto");
    }

    await connection.beginTransaction();

    let subtotalVenta = 0;
    let isvVenta = 0;

    for (const item of productos) {
      const [producto] = await connection.query(
        'SELECT * FROM productos WHERE id_producto = ? AND estado = "activo"',
        [item.id_producto],
      );

      if (producto.length === 0) {
        throw new Error(`Producto con ID ${item.id_producto} no encontrado`);
      }

      const precio = Number(producto[0].precio_venta);
      const subtotal = Number(item.cantidad) * precio;

      const tipoIsv = String(producto[0].tipo_isv || "0");

      let isv = 0;

      if (tipoIsv === "15") {
        isv = subtotal * 0.15;
      }

      subtotalVenta += subtotal;
      isvVenta += isv;
    }

    const descuentoFinal = Number(descuento) || 0;
    const totalVenta = subtotalVenta + isvVenta - descuentoFinal;

    const [resultadoVenta] = await connection.query(
      `
      INSERT INTO ventas
      (
        id_cliente,
        id_usuario,
        id_turno,
        id_metodo_pago,
        rtn_cliente_factura,
        fecha,
        subtotal,
        isv,
        descuento,
        total,
        estado,
        sincronizado,
        origen_venta
      )
      VALUES (?, ?, ?, ?, ?, NOW(), ?, ?, ?, ?, 'activa', 1, ?)
      `,
      [
        id_cliente || null,
        id_usuario,
        id_turno,
        id_metodo_pago,
        rtn_cliente_factura || null,
        subtotalVenta,
        isvVenta,
        descuentoFinal,
        totalVenta,
        origen_venta,
      ],
    );

    const id_venta = resultadoVenta.insertId;

    for (const item of productos) {
      const [producto] = await connection.query(
        "SELECT * FROM productos WHERE id_producto = ?",
        [item.id_producto],
      );

      const precio = Number(producto[0].precio_venta);
      const subtotal = Number(item.cantidad) * precio;

      const tipoIsv = String(producto[0].tipo_isv || "0");

      let isv = 0;

      if (tipoIsv === "15") {
        isv = subtotal * 0.15;
      }

      const total = subtotal + isv;

      await connection.query(
        `
        INSERT INTO detalle_venta
        (id_venta, id_producto, cantidad, precio_unitario, subtotal, isv, total)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        `,
        [
          id_venta,
          item.id_producto,
          item.cantidad,
          precio,
          subtotal,
          isv,
          total,
        ],
      );

      await inventarioService.salidaInventario(connection, {
        id_producto: item.id_producto,
        cantidad: item.cantidad,
        id_usuario,
        motivo: `Venta #${id_venta}`,
      });
    }

    const numeroFactura = await facturacionService.generarFacturaSAR(
      connection,
      id_venta,
    );

    await contabilidadService.generarAsientoVenta(connection, {
      id_venta,
      subtotal: subtotalVenta,
      isv: isvVenta,
      total: totalVenta,
    });

    await connection.commit();

    return {
      mensaje: "Venta registrada y facturada correctamente",
      id_venta,
      numero_factura: numeroFactura,
      subtotal: subtotalVenta,
      isv: isvVenta,
      descuento: descuentoFinal,
      total: totalVenta,
    };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

const listarVentas = async () => {
  const [rows] = await db.query(`
    SELECT
      v.id_venta,
      v.fecha,
      v.subtotal,
      v.isv,
      v.descuento,
      v.total,
      v.estado,
      v.rtn_cliente_factura,
      c.nombre AS cliente,
      u.nombre AS usuario,
      u.nombre AS cajero,
      mp.nombre AS metodo_pago,
      f.numero_factura,
      f.estado AS estado_factura,
      CASE
        WHEN TIME(t.fecha_apertura) >= '07:00:00'
         AND TIME(t.fecha_apertura) < '15:00:00'
        THEN 'Turno mañana'
        WHEN TIME(t.fecha_apertura) >= '15:00:00'
         AND TIME(t.fecha_apertura) <= '21:00:00'
        THEN 'Turno tarde'
        ELSE 'Turno especial'
      END AS nombre_turno
    FROM ventas v
    LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
    INNER JOIN usuarios u ON v.id_usuario = u.id_usuario
    INNER JOIN metodos_pago mp ON v.id_metodo_pago = mp.id_metodo_pago
    LEFT JOIN facturas f ON f.id_venta = v.id_venta
    LEFT JOIN turnos t ON v.id_turno = t.id_turno
    ORDER BY v.fecha DESC
  `);

  return rows;
};

const obtenerVentaPorId = async (id_venta) => {
  const [ventaRows] = await db.query(
    `
    SELECT
      v.*,
      c.nombre AS cliente,
      COALESCE(NULLIF(v.rtn_cliente_factura, ''), c.rtn) AS rtn_cliente,
      c.direccion AS direccion_cliente,
      mp.nombre AS metodo_pago,
      f.id_factura,
      f.numero_factura,
      f.cai,
      f.fecha_emision,
      f.fecha_limite_emision,
      f.rango_autorizado,
      f.nombre_empresa,
      f.rtn_empresa,
      f.direccion_empresa,
      f.nombre_cliente,
      f.rtn_cliente AS rtn_cliente_facturado,
      f.direccion_cliente,
      f.estado AS estado_factura
    FROM ventas v
    LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
    INNER JOIN metodos_pago mp ON v.id_metodo_pago = mp.id_metodo_pago
    LEFT JOIN facturas f ON f.id_venta = v.id_venta
    WHERE v.id_venta = ?
    `,
    [id_venta],
  );

  if (ventaRows.length === 0) {
    throw new Error("Venta no encontrada");
  }

  const [detalle] = await db.query(
    `
    SELECT
      dv.id_producto,
      p.codigo,
      p.nombre AS producto,
      dv.cantidad,
      dv.precio_unitario,
      dv.subtotal,
      dv.isv,
      dv.total
    FROM detalle_venta dv
    INNER JOIN productos p ON dv.id_producto = p.id_producto
    WHERE dv.id_venta = ?
    `,
    [id_venta],
  );

  return {
    ...ventaRows[0],
    detalle,
  };
};

module.exports = {
  registrarVenta,
  listarVentas,
  obtenerVentaPorId,
};
