const verificarRol = (rolesPermitidos) => {
    return (req, res, next) => {
        try {
            if (!req.usuario) {
                return res.status(401).json({
                    mensaje: 'Usuario no autenticado'
                });
            }

            const rolUsuario = req.usuario.rol;

            if (!rolesPermitidos.includes(rolUsuario)) {
                return res.status(403).json({
                    mensaje: 'No tiene permisos'
                });
            }

            next();
        } catch (error) {
            return res.status(500).json({
                mensaje: 'Error al verificar permisos'
            });
        }
    };
};

module.exports = verificarRol;