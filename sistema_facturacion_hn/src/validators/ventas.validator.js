const AppError = require("../errors/AppError");

const validarVenta = (datosVenta) => {
  if (!datosVenta) {
    throw new AppError("Los datos de la venta son obligatorios", 400);
  }

  const { id_turno, id_metodo_pago, productos, descuento = 0 } = datosVenta;

  if (!id_turno) {
    throw new AppError("El turno es obligatorio", 400);
  }

  if (!id_metodo_pago) {
    throw new AppError("El método de pago es obligatorio", 400);
  }

  if (!Array.isArray(productos) || productos.length === 0) {
    throw new AppError("Debe agregar al menos un producto a la venta", 400);
  }

  if (descuento < 0) {
    throw new AppError("El descuento no puede ser negativo", 400);
  }

  productos.forEach((producto, index) => {
    if (!producto.id_producto) {
      throw new AppError(
        `El producto en la posición ${index + 1} no tiene id_producto`,
        400,
      );
    }

    if (!producto.cantidad || producto.cantidad <= 0) {
      throw new AppError(
        `La cantidad del producto ${producto.id_producto} debe ser mayor a 0`,
        400,
      );
    }
  });
};

module.exports = {
  validarVenta,
};
