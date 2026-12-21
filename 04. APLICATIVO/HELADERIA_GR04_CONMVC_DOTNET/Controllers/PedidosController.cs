using System.ComponentModel.DataAnnotations;
using System.Web;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    // Los pedidos son historicos: se consultan, no se borran
    [Permiso("Pedidos/Index")]
    public class PedidosController : Controller
    {
        public ActionResult Index(FiltroPedidos filtro)
        {
            ViewBag.Filtro = filtro;
            ViewBag.Helados = PedidoDatos.Sabores("HEPIT_SABHEL", Catalogo.Helados);
            ViewBag.Conos = PedidoDatos.Sabores("HEPIT_SABCON", Catalogo.Conos);
            return View(PedidoDatos.Listar(filtro));
        }

        public ActionResult Detalle(int id)
        {
            var pedido = PedidoDatos.Obtener(id);
            if (pedido == null) return RedirectToAction("Index");
            return View(pedido);
        }

        [HttpPost]
        public ActionResult Cliente(int id, string nombre, string apellido, string correo, string cedula, bool? quitarFoto, HttpPostedFileBase foto)
        {
            var pedido = PedidoDatos.Obtener(id);
            if (pedido == null) return RedirectToAction("Index");
            var c = pedido.Cliente;
            c.Nombre = Limpio(nombre);
            c.Apellido = Limpio(apellido);
            c.Correo = Limpio(correo);
            c.Cedula = Limpio(cedula);

            string error = null;
            if ((c.Nombre ?? "").Length > 50 || (c.Apellido ?? "").Length > 50) error = "Nombre y apellido admiten hasta 50 caracteres.";
            else if (c.Correo != null && (c.Correo.Length > 100 || !new EmailAddressAttribute().IsValid(c.Correo))) error = "El correo no tiene un formato válido.";
            else if (c.Cedula != null && !CedulaEcuatorianaAttribute.EsValida(c.Cedula)) error = "La cédula no es válida.";
            else if (c.Cedula != null && PedidoDatos.CedulaEnUso(c.Cedula, c.IdCliente)) error = "Otro cliente ya tiene esa cédula.";
            else if (Imagenes.Hay(foto)) error = Imagenes.Error(foto);

            if (error != null) TempData["Error"] = error;
            else
            {
                if (Imagenes.Hay(foto)) c.FotoPerfil = Imagenes.Guardar(foto, "/Content/Fotos");
                else if (quitarFoto == true) c.FotoPerfil = null;
                PedidoDatos.ActualizarCliente(c);
                TempData["Mensaje"] = "Datos del cliente actualizados.";
            }
            return RedirectToAction("Detalle", new { id });
        }

        private static string Limpio(string s)
        {
            return string.IsNullOrWhiteSpace(s) ? null : s.Trim();
        }
    }
}
