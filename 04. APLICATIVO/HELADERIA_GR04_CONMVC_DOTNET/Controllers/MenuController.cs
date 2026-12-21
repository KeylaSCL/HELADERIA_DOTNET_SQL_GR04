using System.Web.Mvc;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    [Sesion]
    public class MenuController : Controller
    {
        public ActionResult Index() { return View(); }
    }
}
