const ventasService = require("../services/ventas.service");

const listarVentas = async (req, res, next) => {
  try {
    const ventas = await ventasService.listarVentas();
    res.json(ventas);
  } catch (error) {
    next(error);
  }
};

const obtenerVentaPorId = async (req, res, next) => {
  try {
    const { id } = req.params;
    const venta = await ventasService.obtenerVentaPorId(id);
    res.json(venta);
  } catch (error) {
    next(error);
  }
};

const registrarVenta = async (req, res, next) => {
  try {
    const datosVenta = req.body;
    const id_usuario = req.usuario.id_usuario;

    const resultado = await ventasService.registrarVenta(
      datosVenta,
      id_usuario,
    );

    res.status(201).json(resultado);
  } catch (error) {
    next(error);
  }
};

module.exports = {
  listarVentas,
  obtenerVentaPorId,
  registrarVenta,
};
