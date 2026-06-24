const turnosService = require("../services/turnos.service");

const listarTurnos = async (req, res, next) => {
  try {
    const data = await turnosService.listarTurnos();

    res.json({
      success: true,
      message: "Turnos obtenidos correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const abrirTurno = async (req, res, next) => {
  try {
    const idUsuario =
      req.usuario?.id_usuario || req.user?.id_usuario || req.usuario?.id;

    const { monto_inicial } = req.body;

    const data = await turnosService.abrirTurno({
      id_usuario: idUsuario,
      monto_inicial,
    });

    res.json({
      success: true,
      message: "Turno abierto correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

const cerrarTurno = async (req, res, next) => {
  try {
    const { id_turno } = req.params;
    const { monto_final } = req.body;

    const data = await turnosService.cerrarTurno({
      id_turno,
      monto_final,
    });

    res.json({
      success: true,
      message: "Turno cerrado correctamente",
      data,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  listarTurnos,
  abrirTurno,
  cerrarTurno,
};
