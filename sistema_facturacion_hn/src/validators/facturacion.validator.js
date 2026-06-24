const validarConfiguracionSAR = (config) => {
  if (!config) {
    throw new Error("No existe configuracion SAR activa");
  }

  if (!config.cai) {
    throw new Error("La configuracion SAR no tiene CAI");
  }

  if (!config.rango_inicial || !config.rango_final) {
    throw new Error("La configuracion SAR no tiene rango autorizado");
  }

  if (!config.correlativo_actual) {
    throw new Error("La configuracion SAR no tiene correlativo actual");
  }

  if (!config.fecha_limite_emision) {
    throw new Error("La configuracion SAR no tiene fecha limite de emision");
  }

  const hoy = new Date();
  const fechaLimite = new Date(config.fecha_limite_emision);

  if (hoy > fechaLimite) {
    throw new Error("La fecha limite de emision SAR ya vencio");
  }
};

module.exports = {
  validarConfiguracionSAR,
};
