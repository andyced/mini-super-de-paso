const extraerNumeroCorrelativo = (numeroFactura) => {
    const partes = numeroFactura.split('-');
    return Number(partes[3]);
};

const formatearNumeroFactura = (establecimiento, puntoEmision, tipoDocumento, correlativo) => {
    const correlativoFormateado = String(correlativo).padStart(8, '0');
    return `${establecimiento}-${puntoEmision}-${tipoDocumento}-${correlativoFormateado}`;
};

const validarRangoFactura = (config) => {
    const correlativoActual = Number(config.correlativo_actual);

    const inicio = extraerNumeroCorrelativo(config.rango_inicial);
    const fin = extraerNumeroCorrelativo(config.rango_final);

    if (correlativoActual < inicio) {
        throw new Error('El correlativo actual es menor al rango inicial autorizado');
    }

    if (correlativoActual > fin) {
        throw new Error('Se agotó el rango autorizado de facturación SAR');
    }
};

module.exports = {
    extraerNumeroCorrelativo,
    formatearNumeroFactura,
    validarRangoFactura
};