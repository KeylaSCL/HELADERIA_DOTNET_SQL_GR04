using System.Web.Mvc;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    public class AyudaController : Controller
    {
        [Permiso("Ayuda/AcercaDe")]
        public ActionResult AcercaDe() { return View(); }

        [Permiso("Ayuda/EnLinea")]
        public ActionResult EnLinea() { return View(); }
    }
}
