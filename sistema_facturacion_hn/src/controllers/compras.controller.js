const comprasService = require("../services/compras.service");

const listarCompras = async (req, res, next) => {
  try {
    const compras = await comprasService.listarCompras();
    res.json(compras);
  } catch (error) {
    next(error);
  }
};

const obtenerCompraPorId = async (req, res, next) => {
  try {
    const { id } = req.params;
    const compra = await comprasService.obtenerCompraPorId(id);

    res.json(compra);
  } catch (error) {
    next(error);
  }
};

const registrarCompra = async (req, res, next) => {
  try {
    const datosCompra = req.body;
    const id_usuario = req.usuario.id_usuario;

    const resultado = await comprasService.registrarCompra(
      datosCompra,
      id_usuario,
    );

    res.status(201).json(resultado);
  } catch (error) {
    next(error);
  }
};

module.exports = {
  listarCompras,
  obtenerCompraPorId,
  registrarCompra,
};
