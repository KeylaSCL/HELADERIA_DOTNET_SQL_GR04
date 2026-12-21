using System.Linq;
using System.Web.Mvc;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    // Pantalla generica "en construccion" para las opciones aun no desarrolladas.
    // El permiso se verifica con la ruta completa (Proximamente/Index/{id}) asignada al perfil.
    [Sesion]
    public class ProximamenteController : Controller
    {
        public ActionResult Index(string id)
        {
            var ruta = "Proximamente/Index/" + id;
            var opcion = SesionUsuario.Actual.Opciones.FirstOrDefault(o => o.Ruta.Equals(ruta, System.StringComparison.OrdinalIgnoreCase));
            if (opcion == null)
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Denegado.cshtml");
            }
            ViewBag.Titulo = opcion.Nombre;
            ViewBag.Ubicacion = opcion.Grupo + (opcion.Categoria != null ? " › " + opcion.Categoria : "");
            return View();
        }
    }
}
