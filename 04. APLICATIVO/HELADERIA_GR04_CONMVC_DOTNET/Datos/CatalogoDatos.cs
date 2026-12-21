using System.Collections.Generic;
using Heladeria.Models;

namespace Heladeria.Datos
{
    // Los tres catalogos comparten estructura; el tipo se elige de esta lista fija
    public class Catalogo
    {
        public string Tabla, Pre, Clave, Titulo, Accion, Carpeta;

        // Columnas codificadas de la tabla (prefijo de 5 letras + campo)
        public string Codigo { get { return Pre + "_CODIGO"; } }
        public string Nombre { get { return Pre + "_NOMBRE"; } }
        public string Imagen { get { return Pre + "_IMAGEN"; } }
        public string Activo { get { return Pre + "_ACTIVO"; } }

        public static readonly Catalogo Helados = new Catalogo { Tabla = "HESAH_SABHE", Pre = "HESAH", Clave = "IdSaborHelado", Titulo = "Sabores de helado", Accion = "SaboresHelado", Carpeta = "/Content/Imagenes/Helados" };
        public static readonly Catalogo Conos = new Catalogo { Tabla = "HESAC_SABCO", Pre = "HESAC", Clave = "IdSaborCono", Titulo = "Sabores de cono", Accion = "SaboresCono", Carpeta = "/Content/Imagenes/Conos" };
        public static readonly Catalogo Extras = new Catalogo { Tabla = "HEEXT_EXTRA", Pre = "HEEXT", Clave = "IdExtra", Titulo = "Extras", Accion = "Extras", Carpeta = "/Content/Imagenes/Extras" };
    }

    public static class CatalogoDatos
    {
        public static List<ItemCatalogo> Listar(Catalogo c, string texto = null, bool? activo = null)
        {
            return Conexion.Lista(dr => new ItemCatalogo
            {
                Id = (int)dr[c.Clave],
                Nombre = dr.Texto("Nombre"),
                Imagen = dr.Texto("Imagen"),
                Activo = (bool)dr["Activo"]
            }, "SELECT " + c.Codigo + " " + c.Clave + ", " + c.Nombre + " Nombre, " + c.Imagen + " Imagen, " + c.Activo + " Activo FROM " + c.Tabla +
            " WHERE (@texto IS NULL OR " + c.Nombre + " LIKE @texto) AND (@activo IS NULL OR " + c.Activo + " = @activo) ORDER BY " + c.Codigo,
            "@texto", Conexion.Como(texto), "@activo", activo);
        }

        public static bool ExisteNombre(Catalogo c, string nombre, int idPropio)
        {
            return (int)Conexion.Escalar("SELECT COUNT(*) FROM " + c.Tabla + " WHERE " + c.Nombre + " = @n AND " + c.Codigo + " <> @id",
                "@n", nombre, "@id", idPropio) > 0;
        }

        public static void Crear(Catalogo c, string nombre, string imagen)
        {
            Conexion.Ejecutar("INSERT INTO " + c.Tabla + " (" + c.Nombre + ", " + c.Imagen + ", " + c.Activo + ") VALUES (@n, @i, 1)", "@n", nombre, "@i", imagen);
        }

        // Si no llega imagen nueva se conserva la anterior
        public static void Modificar(Catalogo c, int id, string nombre, string imagen, bool activo)
        {
            Conexion.Ejecutar("UPDATE " + c.Tabla + " SET " + c.Nombre + " = @n, " + c.Imagen + " = COALESCE(NULLIF(@i, ''), " + c.Imagen + "), " + c.Activo + " = @a WHERE " + c.Codigo + " = @id",
                "@n", nombre, "@i", imagen ?? "", "@a", activo, "@id", id);
        }

        public static void CambiarEstado(Catalogo c, int id, bool activo)
        {
            Conexion.Ejecutar("UPDATE " + c.Tabla + " SET " + c.Activo + " = @a WHERE " + c.Codigo + " = @id", "@a", activo, "@id", id);
        }
    }
}
