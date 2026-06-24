const express = require("express");
const cors = require("cors");
const errorHandler = require("./middleware/errorHandler");
const authRoutes = require("./routes/auth.routes");
const productosRoutes = require("./routes/productos.routes");
const inventarioRoutes = require("./routes/inventario.routes");
const comprasRoutes = require("./routes/compras.routes");
const ventasRoutes = require("./routes/ventas.routes");
const cajaRoutes = require("./routes/caja.routes");
const dashboardRoutes = require("./routes/dashboard.routes");
const reportesRoutes = require("./routes/reportes.routes");
const facturacionRoutes = require("./routes/facturacion.routes");
const clientesRoutes = require("./routes/clientes.routes");
const turnosRoutes = require("./routes/turnos.routes");

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get("/", (req, res) => {
  res.json({
    sistema: "Mini Super De Paso",
    estado: "API funcionando",
  });
});

app.use("/api/auth", authRoutes);
app.use("/api/productos", productosRoutes);
app.use("/api/inventario", inventarioRoutes);
app.use("/api/compras", comprasRoutes);
app.use("/api/ventas", ventasRoutes);
app.use("/api/caja", cajaRoutes);
app.use("/api/dashboard", dashboardRoutes);
app.use("/api/reportes", reportesRoutes);
app.use("/api/facturacion", facturacionRoutes);
app.use("/api/clientes", clientesRoutes);
app.use("/api/turnos", turnosRoutes);
app.use(errorHandler);
module.exports = app;
