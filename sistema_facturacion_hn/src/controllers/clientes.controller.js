const clientesService = require("../services/clientes.service");

const listarClientes = async (req, res, next) => {
  try {
    const data = await clientesService.listarClientes();

    res.json({
      success: true,
      message: "Clientes obtenidos correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  listarClientes,
};
