using System;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    // Menu Archivo: conectar / desconectar (importar y exportar estan en construccion)
    public class ArchivoController : Controller
    {
        [Permiso("Archivo/Conectar")]
        public ActionResult Conectar()
        {
            try
            {
                Conexion.Escalar("SELECT 1");
                ViewBag.Conectado = true;
            }
            catch (Exception)
            {
                ViewBag.Conectado = false;
            }
            return View();
        }

        [Permiso("Archivo/Desconectar")]
        public ActionResult Desconectar()
        {
            return RedirectToAction("Salir", "Cuenta");
        }
    }
}
