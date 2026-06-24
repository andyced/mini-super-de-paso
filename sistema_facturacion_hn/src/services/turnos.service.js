const db = require("../config/db");

const listarTurnos = async () => {
  const [rows] = await db.query(`
    SELECT 
      t.id_turno,
      t.id_usuario,
      u.nombre AS cajero,
      t.fecha_apertura,
      t.fecha_cierre,
      t.monto_inicial,
      t.monto_final,
      t.total_ventas,
      t.estado,
      t.tipo_cierre,
      CASE
        WHEN TIME(t.fecha_apertura) >= '07:00:00' 
         AND TIME(t.fecha_apertura) < '15:00:00'
        THEN 'Turno mañana'
        WHEN TIME(t.fecha_apertura) >= '15:00:00' 
         AND TIME(t.fecha_apertura) <= '21:00:00'
        THEN 'Turno tarde'
        ELSE 'Turno especial'
      END AS nombre_turno
    FROM turnos t
    LEFT JOIN usuarios u ON t.id_usuario = u.id_usuario
    ORDER BY t.fecha_apertura DESC
  `);

  return rows;
};

const abrirTurno = async ({ id_usuario, monto_inicial }) => {
  if (!id_usuario) throw new Error("Usuario no identificado");
  if (monto_inicial === undefined || monto_inicial === null) {
    throw new Error("El monto inicial es obligatorio");
  }

  const [abierto] = await db.query(
    `
    SELECT id_turno 
    FROM turnos 
    WHERE id_usuario = ? AND estado = 'abierto'
    LIMIT 1
    `,
    [id_usuario],
  );

  if (abierto.length > 0) {
    throw new Error("Este usuario ya tiene un turno abierto");
  }

  const [result] = await db.query(
    `
    INSERT INTO turnos 
    (id_usuario, fecha_apertura, monto_inicial, total_ventas, estado, tipo_cierre)
    VALUES (?, NOW(), ?, 0, 'abierto', 'manual')
    `,
    [id_usuario, monto_inicial],
  );

  return {
    id_turno: result.insertId,
  };
};

const cerrarTurno = async ({ id_turno, monto_final }) => {
  if (!id_turno) throw new Error("El turno es obligatorio");
  if (monto_final === undefined || monto_final === null) {
    throw new Error("El monto final es obligatorio");
  }

  const [turno] = await db.query(
    `
    SELECT id_turno, estado 
    FROM turnos 
    WHERE id_turno = ?
    LIMIT 1
    `,
    [id_turno],
  );

  if (turno.length === 0) throw new Error("Turno no encontrado");
  if (turno[0].estado === "cerrado")
    throw new Error("El turno ya está cerrado");

  const [ventas] = await db.query(
    `
    SELECT COALESCE(SUM(total), 0) AS total_ventas
    FROM ventas
    WHERE id_turno = ?
      AND estado <> 'anulada'
    `,
    [id_turno],
  );

  const totalVentas = Number(ventas[0].total_ventas || 0);

  await db.query(
    `
    UPDATE turnos
    SET 
      fecha_cierre = NOW(),
      monto_final = ?,
      total_ventas = ?,
      estado = 'cerrado',
      tipo_cierre = 'manual'
    WHERE id_turno = ?
    `,
    [monto_final, totalVentas, id_turno],
  );

  return {
    id_turno,
    total_ventas: totalVentas,
    monto_final,
  };
};

module.exports = {
  listarTurnos,
  abrirTurno,
  cerrarTurno,
};
