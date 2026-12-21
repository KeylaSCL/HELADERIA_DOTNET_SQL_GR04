using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using Heladeria.Models;

namespace Heladeria.Datos
{
    public static class UsuarioDatos
    {
        private const string Consulta =
            "SELECT u.XEUSU_CODIGO IdUsuario, u.XEUSU_NOMUSU NombreUsuario, u.XEUSU_NOMBRE Nombres, u.XEUSU_APELLI Apellidos, u.XEUSU_CORREO Correo, " +
            "u.XEUSU_PASWD ClaveHash, u.XEUSU_HABILI Habilitado, u.XEUSU_FOTO FotoPerfil, p.XEPER_CODIGO IdPerfil, p.XEPER_NOMBRE Perfil FROM XEUSU_USUAR u " +
            "LEFT JOIN XEUXP_USUPE up ON up.XEUSU_CODIGO = u.XEUSU_CODIGO AND up.XEUXP_FECRET IS NULL " +
            "LEFT JOIN XEPER_PERFI p ON p.XEPER_CODIGO = up.XEPER_CODIGO ";

        private static Usuario Leer(IDataRecord dr)
        {
            return new Usuario
            {
                IdUsuario = (int)dr["IdUsuario"],
                NombreUsuario = dr.Texto("NombreUsuario"),
                Nombres = dr.Texto("Nombres"),
                Apellidos = dr.Texto("Apellidos"),
                Correo = dr.Texto("Correo"),
                ClaveHash = dr.Texto("ClaveHash"),
                FotoPerfil = dr.Texto("FotoPerfil"),
                Habilitado = (bool)dr["Habilitado"],
                IdPerfil = dr["IdPerfil"] == DBNull.Value ? 0 : (int)dr["IdPerfil"],
                Perfil = dr.Texto("Perfil") ?? "Invitado"
            };
        }

        public static Usuario PorNombre(string nombre)
        {
            return Conexion.Lista(Leer, Consulta + "WHERE u.XEUSU_NOMUSU = @n", "@n", nombre).FirstOrDefault();
        }

        public static Usuario Obtener(int id)
        {
            return Conexion.Lista(Leer, Consulta + "WHERE u.XEUSU_CODIGO = @id", "@id", id).FirstOrDefault();
        }

        public static List<Usuario> Listar(string texto, bool? habilitado, int? idPerfil)
        {
            return Conexion.Lista(Leer, Consulta +
                "WHERE (@t IS NULL OR u.XEUSU_NOMUSU LIKE @t OR CONCAT(u.XEUSU_NOMBRE, ' ', u.XEUSU_APELLI) LIKE @t) " +
                "AND (@h IS NULL OR u.XEUSU_HABILI = @h) AND (@p IS NULL OR p.XEPER_CODIGO = @p) ORDER BY u.XEUSU_NOMUSU",
                "@t", Conexion.Como(texto), "@h", habilitado, "@p", idPerfil);
        }

        public static bool ExisteNombre(string nombre, int idPropio)
        {
            return (int)Conexion.Escalar("SELECT COUNT(*) FROM XEUSU_USUAR WHERE XEUSU_NOMUSU = @n AND XEUSU_CODIGO <> @id", "@n", nombre, "@id", idPropio) > 0;
        }

        public static int Crear(Usuario u)
        {
            return (int)Conexion.Escalar(
                "INSERT INTO XEUSU_USUAR (XEUSU_NOMUSU, XEUSU_NOMBRE, XEUSU_APELLI, XEUSU_CORREO, XEUSU_PASWD, XEUSU_HABILI, XEUSU_FOTO) OUTPUT INSERTED.XEUSU_CODIGO VALUES (@u, @n, @a, @c, @k, @h, @f)",
                "@u", u.NombreUsuario, "@n", u.Nombres, "@a", u.Apellidos, "@c", u.Correo, "@k", u.ClaveHash, "@h", u.Habilitado, "@f", u.FotoPerfil);
        }

        public static void Modificar(Usuario u)
        {
            Conexion.Ejecutar("UPDATE XEUSU_USUAR SET XEUSU_NOMUSU = @u, XEUSU_NOMBRE = @n, XEUSU_APELLI = @a, XEUSU_CORREO = @c, XEUSU_HABILI = @h, XEUSU_FOTO = @f WHERE XEUSU_CODIGO = @id",
                "@u", u.NombreUsuario, "@n", u.Nombres, "@a", u.Apellidos, "@c", u.Correo, "@h", u.Habilitado, "@f", u.FotoPerfil, "@id", u.IdUsuario);
        }

        public static void CambiarClave(int id, string hash)
        {
            Conexion.Ejecutar("UPDATE XEUSU_USUAR SET XEUSU_PASWD = @k WHERE XEUSU_CODIGO = @id", "@k", hash, "@id", id);
        }

        // Administradores habilitados sin contar el usuario indicado
        public static int OtrosAdministradores(int excluido)
        {
            return Listar(null, true, null).Count(u => u.Perfil == "Administrador" && u.IdUsuario != excluido);
        }
    }

    public static class PerfilDatos
    {
        public static List<Perfil> Listar()
        {
            return Conexion.Lista(dr => new Perfil
            {
                IdPerfil = (int)dr["IdPerfil"],
                Nombre = dr.Texto("Nombre"),
                Observacion = dr.Texto("Observacion"),
                EsSistema = (bool)dr["EsSistema"],
                CantidadUsuarios = (int)dr["Usuarios"],
                CantidadOpciones = (int)dr["Opciones"]
            }, "SELECT p.XEPER_CODIGO IdPerfil, p.XEPER_NOMBRE Nombre, p.XEPER_OBSERV Observacion, p.XEPER_ESSIST EsSistema, " +
               "(SELECT COUNT(*) FROM XEUXP_USUPE WHERE XEPER_CODIGO = p.XEPER_CODIGO AND XEUXP_FECRET IS NULL) Usuarios, " +
               "(SELECT COUNT(*) FROM XEOXP_OPCPE WHERE XEPER_CODIGO = p.XEPER_CODIGO AND XEOXP_FECRET IS NULL) Opciones FROM XEPER_PERFI p ORDER BY p.XEPER_CODIGO");
        }

        public static bool ExisteNombre(string nombre, int idPropio)
        {
            return (int)Conexion.Escalar("SELECT COUNT(*) FROM XEPER_PERFI WHERE XEPER_NOMBRE = @n AND XEPER_CODIGO <> @id", "@n", nombre, "@id", idPropio) > 0;
        }

        // El perfil nuevo recibe las opciones comunes
        public static void Crear(string nombre, string observacion)
        {
            Conexion.Ejecutar(
                "SET XACT_ABORT ON; BEGIN TRAN; INSERT INTO XEPER_PERFI (XEPER_NOMBRE, XEPER_OBSERV) VALUES (@n, @o); " +
                "DECLARE @id int = SCOPE_IDENTITY(); INSERT INTO XEOXP_OPCPE (XEPER_CODIGO, XEOPC_CODIGO) SELECT @id, XEOPC_CODIGO FROM XEOPC_OPCIO WHERE XEOPC_ESCOMU = 1; COMMIT",
                "@n", nombre, "@o", observacion);
        }

        // Los perfiles del sistema conservan su nombre
        public static void Modificar(int id, string nombre, string observacion)
        {
            Conexion.Ejecutar("UPDATE XEPER_PERFI SET XEPER_NOMBRE = CASE WHEN XEPER_ESSIST = 1 THEN XEPER_NOMBRE ELSE @n END, XEPER_OBSERV = @o WHERE XEPER_CODIGO = @id",
                "@n", nombre, "@o", observacion, "@id", id);
        }

        // Elimina un perfil sin usuarios vigentes; su historial de asignaciones se borra con el
        public static void Eliminar(int id)
        {
            Conexion.Ejecutar(
                "SET XACT_ABORT ON; BEGIN TRAN; DELETE FROM XEOXP_OPCPE WHERE XEPER_CODIGO = @id; DELETE FROM XEUXP_USUPE WHERE XEPER_CODIGO = @id; DELETE FROM XEPER_PERFI WHERE XEPER_CODIGO = @id AND XEPER_ESSIST = 0; COMMIT",
                "@id", id);
        }
    }

    public static class AsignacionDatos
    {
        private static OpcionMenu Leer(IDataRecord dr)
        {
            return new OpcionMenu
            {
                IdOpcion = (int)dr["IdOpcion"],
                Grupo = dr.Texto("Grupo"),
                Categoria = dr.Texto("Categoria"),
                Nombre = dr.Texto("Nombre"),
                Ruta = dr.Texto("Ruta"),
                EsComun = (bool)dr["EsComun"],
                NuevaPestana = (bool)dr["NuevaPestana"],
                Asignada = (bool)dr["Asignada"]
            };
        }

        // Todas las opciones, marcando las vigentes del perfil
        public static List<OpcionMenu> Opciones(int idPerfil)
        {
            return Conexion.Lista(Leer,
                "SELECT o.XEOPC_CODIGO IdOpcion, o.XEOPC_GRUPO Grupo, o.XEOPC_CATEGO Categoria, o.XEOPC_NOMBRE Nombre, o.XEOPC_RUTA Ruta, o.XEOPC_ESCOMU EsComun, o.XEOPC_NUEPES NuevaPestana, " +
                "CAST(CASE WHEN op.XEOPC_CODIGO IS NULL THEN 0 ELSE 1 END AS bit) Asignada FROM XEOPC_OPCIO o " +
                "LEFT JOIN XEOXP_OPCPE op ON op.XEOPC_CODIGO = o.XEOPC_CODIGO AND op.XEPER_CODIGO = @p AND op.XEOXP_FECRET IS NULL ORDER BY o.XEOPC_ORDEN",
                "@p", idPerfil);
        }

        // Menu de un usuario: opciones de su perfil vigente mas las comunes
        public static List<OpcionMenu> MenuDe(Usuario u)
        {
            return Opciones(u.IdPerfil).Where(o => o.Asignada || o.EsComun).ToList();
        }

        // Retira lo desmarcado y agrega lo nuevo: todo o nada
        public static void GuardarOpciones(int idPerfil, IEnumerable<int> marcadas)
        {
            var actuales = Opciones(idPerfil).Where(o => o.Asignada).Select(o => o.IdOpcion).ToList();
            using (var cn = Conexion.Abrir())
            using (var tx = cn.BeginTransaction())
            {
                foreach (var id in actuales.Except(marcadas))
                    Conexion.Comando(cn, tx, "UPDATE XEOXP_OPCPE SET XEOXP_FECRET = GETDATE() WHERE XEPER_CODIGO = @p AND XEOPC_CODIGO = @o AND XEOXP_FECRET IS NULL",
                        "@p", idPerfil, "@o", id).ExecuteNonQuery();
                foreach (var id in marcadas.Except(actuales))
                    Conexion.Comando(cn, tx, "INSERT INTO XEOXP_OPCPE (XEPER_CODIGO, XEOPC_CODIGO) VALUES (@p, @o)", "@p", idPerfil, "@o", id).ExecuteNonQuery();
                tx.Commit();
            }
        }

        private static void Asignar(SqlConnection cn, SqlTransaction tx, int idUsuario, int idPerfil)
        {
            Conexion.Comando(cn, tx, "UPDATE XEUXP_USUPE SET XEUXP_FECRET = GETDATE() WHERE XEUSU_CODIGO = @u AND XEUXP_FECRET IS NULL AND XEPER_CODIGO <> @p",
                "@u", idUsuario, "@p", idPerfil).ExecuteNonQuery();
            Conexion.Comando(cn, tx, "IF NOT EXISTS (SELECT 1 FROM XEUXP_USUPE WHERE XEUSU_CODIGO = @u AND XEUXP_FECRET IS NULL) INSERT INTO XEUXP_USUPE (XEUSU_CODIGO, XEPER_CODIGO) VALUES (@u, @p)",
                "@u", idUsuario, "@p", idPerfil).ExecuteNonQuery();
        }

        // Cambios de perfil de varios usuarios en una sola transaccion (clave: usuario, valor: perfil)
        public static void GuardarUsuarios(IDictionary<int, int> cambios)
        {
            using (var cn = Conexion.Abrir())
            using (var tx = cn.BeginTransaction())
            {
                foreach (var cambio in cambios) Asignar(cn, tx, cambio.Key, cambio.Value);
                tx.Commit();
            }
        }
    }
}
