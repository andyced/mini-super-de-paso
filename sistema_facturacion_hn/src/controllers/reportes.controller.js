const reportesService = require("../services/reportes.service");

const ventas = async (req, res, next) => {
  try {
    const { fecha_inicio, fecha_fin } = req.query;
    const data = await reportesService.reporteVentas(fecha_inicio, fecha_fin);

    res.json({
      success: true,
      message: "Reporte de ventas obtenido correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const compras = async (req, res, next) => {
  try {
    const { fecha_inicio, fecha_fin } = req.query;
    const data = await reportesService.reporteCompras(fecha_inicio, fecha_fin);

    res.json({
      success: true,
      message: "Reporte de compras obtenido correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const inventario = async (req, res, next) => {
  try {
    const data = await reportesService.reporteInventario();

    res.json({
      success: true,
      message: "Reporte de inventario obtenido correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const facturas = async (req, res, next) => {
  try {
    const { fecha_inicio, fecha_fin } = req.query;
    const data = await reportesService.reporteFacturas(fecha_inicio, fecha_fin);

    res.json({
      success: true,
      message: "Reporte de facturas obtenido correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  ventas,
  compras,
  inventario,
  facturas,
};
