using System.Data;

namespace Heladeria.Datos
{
    public static class ReporteDatos
    {
        public static DataTable Clientes()
        {
            return Conexion.Tabla(
                "SELECT ISNULL(c.HECLI_CEDULA, '') Cedula, ISNULL(c.HECLI_NOMBRE, '') Nombre, ISNULL(c.HECLI_APELLI, '') Apellido, ISNULL(c.HECLI_CORREO, '') Correo, COUNT(p.HEPED_CODIGO) Pedidos " +
                "FROM HECLI_CLIEN c LEFT JOIN HEPED_PEDID p ON p.HECLI_CODIGO = c.HECLI_CODIGO " +
                "GROUP BY c.HECLI_CODIGO, c.HECLI_CEDULA, c.HECLI_NOMBRE, c.HECLI_APELLI, c.HECLI_CORREO ORDER BY c.HECLI_APELLI, c.HECLI_NOMBRE");
        }

        public static DataTable Menu()
        {
            return Conexion.Tabla(
                "SELECT 'Sabores de helado' Catalogo, HESAH_NOMBRE Nombre, IIF(HESAH_ACTIVO = 1, 'Activo', 'Inactivo') Estado FROM HESAH_SABHE " +
                "UNION ALL SELECT 'Sabores de cono', HESAC_NOMBRE, IIF(HESAC_ACTIVO = 1, 'Activo', 'Inactivo') FROM HESAC_SABCO " +
                "UNION ALL SELECT 'Extras', HEEXT_NOMBRE, IIF(HEEXT_ACTIVO = 1, 'Activo', 'Inactivo') FROM HEEXT_EXTRA ORDER BY 1 DESC, 2");
        }

        public static DataTable Resumen()
        {
            return Conexion.Tabla(
                "SELECT '1. Helado' Tipo, HEPIT_SABHEL Sabor, COUNT(*) Cantidad FROM HEPIT_ITEM GROUP BY HEPIT_SABHEL " +
                "UNION ALL SELECT '2. Cono', HEPIT_SABCON, COUNT(*) FROM HEPIT_ITEM GROUP BY HEPIT_SABCON " +
                "UNION ALL SELECT '3. Extra', HEPXE_EXTRA, COUNT(*) FROM HEPXE_PEDEX GROUP BY HEPXE_EXTRA ORDER BY 1, 3 DESC");
        }
    }
}
