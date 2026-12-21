using System.Web;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    public class CatalogosController : Controller
    {
        [Permiso("Catalogos/SaboresHelado")]
        public ActionResult SaboresHelado(string texto, string estado) { return Listado(Catalogo.Helados, texto, estado); }

        [Permiso("Catalogos/SaboresCono")]
        public ActionResult SaboresCono(string texto, string estado) { return Listado(Catalogo.Conos, texto, estado); }

        [Permiso("Catalogos/Extras")]
        public ActionResult Extras(string texto, string estado) { return Listado(Catalogo.Extras, texto, estado); }

        [HttpPost, Permiso("Catalogos/SaboresHelado")]
        public ActionResult SaboresHelado(string operacion, int? id, string nombre, bool? activo, HttpPostedFileBase imagen) { return Operar(Catalogo.Helados, operacion, id, nombre, activo, imagen); }

        [HttpPost, Permiso("Catalogos/SaboresCono")]
        public ActionResult SaboresCono(string operacion, int? id, string nombre, bool? activo, HttpPostedFileBase imagen) { return Operar(Catalogo.Conos, operacion, id, nombre, activo, imagen); }

        [HttpPost, Permiso("Catalogos/Extras")]
        public ActionResult Extras(string operacion, int? id, string nombre, bool? activo, HttpPostedFileBase imagen) { return Operar(Catalogo.Extras, operacion, id, nombre, activo, imagen); }

        private ActionResult Listado(Catalogo c, string texto, string estado)
        {
            ViewBag.Catalogo = c;
            ViewBag.Texto = texto;
            ViewBag.Estado = estado;
            bool? activo = estado == "activos" ? true : estado == "inactivos" ? false : (bool?)null;
            return View("Index", CatalogoDatos.Listar(c, texto, activo));
        }

        private ActionResult Operar(Catalogo c, string operacion, int? id, string nombre, bool? activo, HttpPostedFileBase imagen)
        {
            if (operacion == "estado")
            {
                CatalogoDatos.CambiarEstado(c, id ?? 0, activo ?? false);
                TempData["Mensaje"] = (activo ?? false) ? "El elemento quedó activo." : "El elemento quedó inactivo.";
                return RedirectToAction(c.Accion);
            }

            nombre = (nombre ?? "").Trim();
            string error = null;
            if (nombre.Length == 0) error = "El nombre es obligatorio.";
            else if (nombre.Length > 50) error = "El nombre admite hasta 50 caracteres.";
            else if (CatalogoDatos.ExisteNombre(c, nombre, id ?? 0)) error = "Ya existe un elemento con ese nombre.";
            else if (Imagenes.Hay(imagen)) error = Imagenes.Error(imagen);
            else if (operacion == "crear") error = "Seleccione una imagen.";

            if (error != null)
            {
                TempData["Error"] = error;
                return RedirectToAction(c.Accion);
            }

            var ruta = Imagenes.Hay(imagen) ? Imagenes.Guardar(imagen, c.Carpeta) : null;
            if (operacion == "crear") CatalogoDatos.Crear(c, nombre, ruta);
            else CatalogoDatos.Modificar(c, id ?? 0, nombre, ruta, activo ?? false);
            TempData["Mensaje"] = "Cambios guardados.";
            return RedirectToAction(c.Accion);
        }
    }
}
