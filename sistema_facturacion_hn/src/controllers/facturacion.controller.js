const PDFDocument = require("pdfkit");
const facturacionService = require("../services/facturacion.service");

const anularFactura = async (req, res, next) => {
  try {
    const { id_venta } = req.params;
    const { motivo } = req.body;
    const idUsuario = req.usuario.id_usuario;

    if (!motivo || motivo.trim() === "") {
      throw new Error("El motivo de anulación es obligatorio");
    }

    const resultado = await facturacionService.anularFacturaPorVenta(
      id_venta,
      idUsuario,
      motivo,
    );

    res.json(resultado);
  } catch (error) {
    next(error);
  }
};

const generarPdfFactura = async (req, res, next) => {
  try {
    const { id_venta } = req.params;
    const data = await facturacionService.obtenerDatosFacturaPDF(id_venta);

    const factura = data.factura;
    const venta = data.venta;
    const detalle = data.detalle;

    const doc = new PDFDocument({
      size: [226, 750],
      margin: 12,
    });

    res.setHeader("Content-Type", "application/pdf");
    res.setHeader(
      "Content-Disposition",
      `inline; filename=factura-${factura.numero_factura}.pdf`,
    );

    doc.pipe(res);

    const center = { align: "center" };
    const line = () => {
      doc.moveDown(0.4);
      doc.text("--------------------------------", center);
      doc.moveDown(0.2);
    };

    if (factura.estado === "anulada") {
      doc
        .save()
        .rotate(-35, { origin: [110, 300] })
        .fontSize(28)
        .fillColor("red")
        .opacity(0.2)
        .text("FACTURA ANULADA", -40, 300, { width: 300, align: "center" })
        .restore();

      doc.opacity(1).fillColor("black");
    }

    doc.font("Helvetica-Bold").fontSize(11);
    doc.text(factura.nombre_empresa || "MINI SUPER DE PASO", center);

    doc.font("Helvetica").fontSize(7);
    doc.text(factura.direccion_empresa || "", center);
    doc.text(`RTN: ${factura.rtn_empresa || "N/A"}`, center);

    line();

    doc.font("Helvetica-Bold").fontSize(10);
    doc.text("FACTURA", center);

    doc.font("Helvetica").fontSize(7);
    doc.text(`No.: ${factura.numero_factura}`);
    doc.text(`Fecha: ${formatearFechaHora(factura.fecha_emision)}`);
    doc.text(`CAI: ${factura.cai || "N/A"}`);
    doc.text(`Rango autorizado:`);
    doc.text(`${factura.rango_autorizado || "N/A"}`);
    doc.text(
      `Fecha límite emisión: ${formatearFecha(factura.fecha_limite_emision)}`,
    );
    doc.text(`Estado: ${String(factura.estado).toUpperCase()}`);

    line();

    doc.font("Helvetica-Bold").fontSize(8);
    doc.text("CLIENTE");

    doc.font("Helvetica").fontSize(7);
    doc.text(`Nombre: ${factura.nombre_cliente || "Consumidor Final"}`);
    doc.text(`RTN: ${factura.rtn_cliente || "Consumidor Final"}`);
    doc.text(`Cajero: ${venta.cajero || "N/A"}`);
    doc.text(`Turno: ${venta.turno || "N/A"}`);
    doc.text(`Pago: ${venta.metodo_pago || "N/A"}`);

    line();

    doc.font("Helvetica-Bold").fontSize(7);
    doc.text("Cant  Producto              Total");

    doc.font("Helvetica").fontSize(7);

    detalle.forEach((item) => {
      const cantidad = String(item.cantidad);
      const producto = String(item.producto).substring(0, 18);
      const total = Number(item.total || 0).toFixed(2);

      doc.text(`${cantidad.padEnd(5)} ${producto.padEnd(18)} L.${total}`);
      doc
        .fontSize(6)
        .text(
          `      P/U: L.${Number(item.precio_unitario || 0).toFixed(2)}  ISV: L.${Number(item.isv || 0).toFixed(2)}`,
        );
      doc.fontSize(7);
    });

    line();

    doc.font("Helvetica-Bold").fontSize(8);
    doc.text(
      `Subtotal:        L. ${Number(factura.subtotal || 0).toFixed(2)}`,
      {
        align: "right",
      },
    );
    doc.text(
      `Descuento:       L. ${Number(factura.descuento || 0).toFixed(2)}`,
      {
        align: "right",
      },
    );
    doc.text(`ISV 15%:         L. ${Number(factura.isv || 0).toFixed(2)}`, {
      align: "right",
    });
    doc.fontSize(10);
    doc.text(`TOTAL:           L. ${Number(factura.total || 0).toFixed(2)}`, {
      align: "right",
    });

    line();

    doc.font("Helvetica").fontSize(6.5);
    doc.text("No. Orden de compra exenta: __________________");
    doc.text("No. Constancia exoneración: _________________");
    doc.text("No. Registro SAG: ___________________________");

    line();

    doc.font("Helvetica-Bold").fontSize(7);
    doc.text("La factura es beneficio de todos, exíjala.", center);
    doc.text("Original: Cliente / Copia: Emisor", center);

    doc.moveDown(0.5);
    doc.font("Helvetica").fontSize(6);
    doc.text("Gracias por su compra.", center);

    doc.end();
  } catch (error) {
    next(error);
  }
};

const formatearFecha = (fecha) => {
  if (!fecha) return "N/A";
  return new Date(fecha).toLocaleDateString("es-HN");
};

const formatearFechaHora = (fecha) => {
  if (!fecha) return "N/A";
  return new Date(fecha).toLocaleString("es-HN", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  });
};

module.exports = {
  anularFactura,
  generarPdfFactura,
};
