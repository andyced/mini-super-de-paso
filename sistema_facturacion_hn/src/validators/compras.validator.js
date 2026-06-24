const AppError = require("../errors/AppError");

const validarCompra = (datosCompra) => {
  if (!datosCompra) {
    throw new AppError("Los datos de la compra son obligatorios", 400);
  }

  const { id_proveedor, productos } = datosCompra;

  if (!id_proveedor) {
    throw new AppError("El proveedor es obligatorio", 400);
  }

  if (!Array.isArray(productos) || productos.length === 0) {
    throw new AppError("Debe agregar al menos un producto a la compra", 400);
  }

  productos.forEach((item, index) => {
    if (!item.id_producto) {
      throw new AppError(
        `El producto en la posición ${index + 1} no tiene id_producto`,
        400,
      );
    }

    if (!item.cantidad || item.cantidad <= 0) {
      throw new AppError(
        `La cantidad del producto en la posición ${index + 1} debe ser mayor a 0`,
        400,
      );
    }

    if (!item.costo_unitario || item.costo_unitario <= 0) {
      throw new AppError(
        `El costo unitario del producto en la posición ${index + 1} debe ser mayor a 0`,
        400,
      );
    }
  });
};

module.exports = {
  validarCompra,
};
