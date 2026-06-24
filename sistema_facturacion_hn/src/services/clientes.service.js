const db = require("../config/db");

const listarClientes = async () => {
  const [rows] = await db.query(`
    SELECT
      id_cliente,
      nombre,
      rtn,
      telefono,
      direccion,
      correo
    FROM clientes
    ORDER BY nombre ASC
  `);

  return rows;
};

module.exports = {
  listarClientes,
};
