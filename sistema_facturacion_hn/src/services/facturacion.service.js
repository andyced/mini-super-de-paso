const db = require("../config/db");
const {
  validarConfiguracionSAR,
} = require("../validators/facturacion.validator");
const {
  formatearNumeroFactura,
  validarRangoFactura,
} = require("./numeracion.service");
const inventarioService = require("./inventario.service");

const generarFacturaSAR = async (connection, idVenta) => {
  const [configRows] = await connection.query(`
    SELECT *
    FROM configuracion_facturacion
    WHERE activo = 1
    LIMIT 1
  `);

  const config = configRows[0];

  validarConfiguracionSAR(config);
  validarRangoFactura(config);

  const [ventaRows] = await connection.query(
    `
    SELECT 
      v.*, 
      c.nombre,
      COALESCE(NULLIF(v.rtn_cliente_factura, ''), c.rtn) AS rtn,
      c.direccion
    FROM ventas v
    LEFT JOIN clientes c ON v.id_cliente = c.id_cliente
    WHERE v.id_venta = ?
    `,
    [idVenta],
  );

  const venta = ventaRows[0];

  if (!venta) {
    throw new Error("La venta no existe");
  }

  const [empresaRows] = await connection.query(`
    SELECT *
    FROM empresa
    LIMIT 1
  `);

  const empresa = empresaRows[0];

  if (!empresa) {
    throw new Error("No existe información de la empresa");
  }

  const numeroFactura = formatearNumeroFactura(
    config.establecimiento,
    config.punto_emision,
    config.tipo_documento,
    config.correlativo_actual,
  );

  const direccionEmpresaFactura = `Nombre comercial: ${
    empresa.nombre_comercial || ""
  }
Dirección: ${empresa.direccion || ""}
Teléfono: ${empresa.telefono || ""}
Correo: ${empresa.correo || ""}`;

  await connection.query(
    `
    INSERT INTO facturas(
      id_venta,
      id_config,
      nombre_cliente,
      rtn_cliente,
      direccion_cliente,
      nombre_empresa,
      rtn_empresa,
      direccion_empresa,
      numero_factura,
      cai,
      fecha_emision,
      fecha_limite_emision,
      rango_autorizado,
      subtotal,
      isv,
      descuento,
      total,
      estado
    )
    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
    `,
    [
      venta.id_venta,
      config.id_config,
      venta.nombre || "Consumidor Final",
      venta.rtn || "",
      venta.direccion || "",
      empresa.nombre_legal,
      empresa.rtn,
      direccionEmpresaFactura,
      numeroFactura,
      config.cai,
      new Date(),
      config.fecha_limite_emision,
      `${config.rango_inicial} - ${config.rango_final}`,
      venta.subtotal,
      venta.isv,
      venta.descuento,
      venta.total,
      "emitida",
    ],
  );

  await connection.query(
    `
    UPDATE configuracion_facturacion
    SET correlativo_actual = correlativo_actual + 1
    WHERE id_config = ?
    `,
    [config.id_config],
  );

  return numeroFactura;
};

const anularFacturaPorVenta = async (idVenta, idUsuario, motivo) => {
  const connection = await db.getConnection();

  try {
    await connection.beginTransaction();

    const [facturaRows] = await connection.query(
      `
      SELECT *
      FROM facturas
      WHERE id_venta = ?
      LIMIT 1
      `,
      [idVenta],
    );

    const factura = facturaRows[0];

    if (!factura) {
      throw new Error("No existe factura para esta venta");
    }

    if (factura.estado === "anulada") {
      throw new Error("Esta factura ya está anulada");
    }

    const [ventaRows] = await connection.query(
      `
      SELECT *
      FROM ventas
      WHERE id_venta = ?
      LIMIT 1
      `,
      [idVenta],
    );

    const venta = ventaRows[0];

    if (!venta) {
      throw new Error("La venta no existe");
    }

    await connection.query(
      `
      INSERT INTO anulaciones_factura
      (id_factura, id_usuario, motivo)
      VALUES (?, ?, ?)
      `,
      [factura.id_factura, idUsuario, motivo],
    );

    await connection.query(
      `
      UPDATE facturas
      SET estado = 'anulada'
      WHERE id_factura = ?
      `,
      [factura.id_factura],
    );

    await connection.query(
      `
      UPDATE ventas
      SET estado = 'anulada'
      WHERE id_venta = ?
      `,
      [idVenta],
    );

    const [detalle] = await connection.query(
      `
      SELECT id_producto, cantidad
      FROM detalle_venta
      WHERE id_venta = ?
      `,
      [idVenta],
    );

    for (const item of detalle) {
      await inventarioService.entradaInventario(connection, {
        id_producto: item.id_producto,
        cantidad: item.cantidad,
        id_usuario: idUsuario,
        motivo: `Anulación de venta #${idVenta}`,
      });
    }

    await connection.commit();

    return {
      mensaje: "Factura anulada correctamente",
      id_venta: idVenta,
      id_factura: factura.id_factura,
      numero_factura: factura.numero_factura,
      estado: "anulada",
      motivo,
    };
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

const obtenerDatosFacturaPDF = async (idVenta) => {
  const [facturaRows] = await db.query(
    `
    SELECT *
    FROM facturas
    WHERE id_venta = ?
    LIMIT 1
    `,
    [idVenta],
  );

  const factura = facturaRows[0];

  if (!factura) {
    throw new Error("No existe factura para esta venta");
  }

  const [ventaRows] = await db.query(
    `
    SELECT 
      v.*,
      u.nombre AS cajero,
      mp.nombre AS metodo_pago,
      CASE
        WHEN TIME(t.fecha_apertura) >= '07:00:00'
         AND TIME(t.fecha_apertura) < '15:00:00'
        THEN 'Turno mañana'
        WHEN TIME(t.fecha_apertura) >= '15:00:00'
         AND TIME(t.fecha_apertura) <= '21:00:00'
        THEN 'Turno tarde'
        ELSE 'Turno especial'
      END AS turno
    FROM ventas v
    LEFT JOIN usuarios u ON v.id_usuario = u.id_usuario
    LEFT JOIN metodos_pago mp ON v.id_metodo_pago = mp.id_metodo_pago
    LEFT JOIN turnos t ON v.id_turno = t.id_turno
    WHERE v.id_venta = ?
    LIMIT 1
    `,
    [idVenta],
  );

  const venta = ventaRows[0] || {};

  const [detalle] = await db.query(
    `
    SELECT 
      p.nombre AS producto,
      dv.cantidad,
      dv.precio_unitario,
      0 AS descuento,
      dv.isv,
      dv.total
    FROM detalle_venta dv
    INNER JOIN productos p ON dv.id_producto = p.id_producto
    WHERE dv.id_venta = ?
    `,
    [idVenta],
  );

  return {
    factura,
    venta,
    detalle,
  };
};

module.exports = {
  generarFacturaSAR,
  anularFacturaPorVenta,
  obtenerDatosFacturaPDF,
};
