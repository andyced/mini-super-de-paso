const express = require("express");
const router = express.Router();

const turnosController = require("../controllers/turnos.controller");
const verificarToken = require("../middleware/auth.middleware");

router.get("/", verificarToken, turnosController.listarTurnos);
router.post("/abrir", verificarToken, turnosController.abrirTurno);
router.post("/cerrar/:id_turno", verificarToken, turnosController.cerrarTurno);

module.exports = router;
