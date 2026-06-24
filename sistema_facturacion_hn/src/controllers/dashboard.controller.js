const dashboardService = require("../services/dashboard.service");

const resumen = async (req, res, next) => {
  try {
    const data = await dashboardService.obtenerResumenDashboard();

    res.json({
      success: true,
      message: "Resumen del dashboard obtenido correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const productosMasVendidos = async (req, res, next) => {
  try {
    const data = await dashboardService.obtenerProductosMasVendidos();

    res.json({
      success: true,
      message: "Productos más vendidos obtenidos correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const ultimasVentas = async (req, res, next) => {
  try {
    const data = await dashboardService.obtenerUltimasVentas();

    res.json({
      success: true,
      message: "Últimas ventas obtenidas correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const productosStockBajo = async (req, res, next) => {
  try {
    const data = await dashboardService.obtenerProductosStockBajo();

    res.json({
      success: true,
      message: "Productos con stock bajo obtenidos correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  resumen,
  productosMasVendidos,
  ultimasVentas,
  productosStockBajo,
};
