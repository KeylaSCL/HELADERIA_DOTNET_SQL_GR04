using System.Linq;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    [Permiso("Perfiles/Index")]
    public class PerfilesController : Controller
    {
        public ActionResult Index()
        {
            return View(PerfilDatos.Listar());
        }

        [HttpPost]
        public ActionResult Guardar(int? id, string nombre, string observacion)
        {
            nombre = (nombre ?? "").Trim();
            observacion = (observacion ?? "").Trim();
            if (nombre.Length == 0 || nombre.Length > 40) TempData["Error"] = "El nombre es obligatorio (hasta 40 caracteres).";
            else if (observacion.Length > 200) TempData["Error"] = "La observación admite hasta 200 caracteres.";
            else if (PerfilDatos.ExisteNombre(nombre, id ?? 0)) TempData["Error"] = "Ya existe un perfil con ese nombre.";
            else
            {
                if (id.HasValue) PerfilDatos.Modificar(id.Value, nombre, observacion);
                else PerfilDatos.Crear(nombre, observacion);
                TempData["Mensaje"] = "Perfil guardado.";
            }
            return RedirectToAction("Index");
        }

        [HttpPost]
        public ActionResult Eliminar(int id)
        {
            var perfil = PerfilDatos.Listar().FirstOrDefault(p => p.IdPerfil == id);
            if (perfil == null) return RedirectToAction("Index");
            if (perfil.EsSistema) TempData["Error"] = "Los perfiles del sistema no se eliminan.";
            else if (perfil.CantidadUsuarios > 0) TempData["Error"] = "No se puede eliminar un perfil con usuarios asignados.";
            else
            {
                PerfilDatos.Eliminar(id);
                TempData["Mensaje"] = "Perfil eliminado.";
            }
            return RedirectToAction("Index");
        }
    }
}
