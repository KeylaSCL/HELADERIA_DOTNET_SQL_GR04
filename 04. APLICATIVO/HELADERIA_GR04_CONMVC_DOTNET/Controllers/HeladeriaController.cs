using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    // Pedido y pago: exige iniciar sesion (el cliente entra siempre por el login)
    [Permiso("Heladeria/Index")]
    public class HeladeriaController : Controller
    {
        private static readonly byte[] Secreto = Guid.NewGuid().ToByteArray();
        private const int MaxHelados = 20;

        public ActionResult Index()
        {
            var m = new PedidoViewModel();
            var u = UsuarioDatos.Obtener(SesionUsuario.Actual.IdUsuario);
            if (u != null)
            {
                m.Nombre = u.Nombres;
                m.Apellido = u.Apellidos;
                m.Correo = u.Correo;
                m.FotoActual = u.FotoPerfil;
                m.Cedula = PedidoDatos.CedulaDeUsuario(u.IdUsuario);
            }
            // Si vuelve desde el pago sin pagar, se conserva lo que ya habia elegido
            var borrador = Session[Borrador] as PedidoViewModel;
            if (borrador != null)
            {
                m.Nombre = borrador.Nombre;
                m.Apellido = borrador.Apellido;
                m.Correo = borrador.Correo;
                m.Cedula = borrador.Cedula;
                m.Items = borrador.Items;
            }
            return View(Catalogos(m));
        }

        private const string Borrador = "BorradorPedido";

        [HttpPost]
        public ActionResult Index(PedidoViewModel m)
        {
            Catalogos(m);
            var actual = UsuarioDatos.Obtener(SesionUsuario.Actual.IdUsuario);
            m.FotoActual = actual == null ? null : actual.FotoPerfil;
            if (m.Items == null || m.Items.Count == 0) m.Items = new List<ItemPedidoViewModel> { new ItemPedidoViewModel() };
            if (m.Items.Count > MaxHelados)
                ModelState.AddModelError("Items", "Un pedido admite hasta " + MaxHelados + " helados.");

            var items = new List<ItemNuevo>();
            for (int i = 0; i < m.Items.Count; i++)
            {
                var it = m.Items[i];
                var helado = m.Helados.FirstOrDefault(x => x.Id == it.IdSaborHelado);
                var cono = m.Conos.FirstOrDefault(x => x.Id == it.IdSaborCono);
                if (it.IdSaborHelado.HasValue && helado == null) ModelState.AddModelError("Items[" + i + "].IdSaborHelado", "Ese sabor de helado ya no está disponible.");
                if (it.IdSaborCono.HasValue && cono == null) ModelState.AddModelError("Items[" + i + "].IdSaborCono", "Ese sabor de cono ya no está disponible.");
                if (helado != null && cono != null)
                    items.Add(new ItemNuevo
                    {
                        Helado = helado.Nombre,
                        Cono = cono.Nombre,
                        Extras = m.Extras.Where(x => (it.IdExtras ?? new int[0]).Contains(x.Id)).Select(x => x.Nombre).ToList()
                    });
            }

            if (Imagenes.Hay(m.Foto) && Imagenes.Error(m.Foto) != null) ModelState.AddModelError("Foto", Imagenes.Error(m.Foto));
            if (!string.IsNullOrWhiteSpace(m.Cedula) && ModelState.IsValidField("Cedula") && PedidoDatos.CedulaDeOtroUsuario(m.Cedula, SesionUsuario.Actual.IdUsuario))
                ModelState.AddModelError("Cedula", "Esa cédula pertenece a otro usuario.");
            if (!ModelState.IsValid) return View(m);

            var cliente = new Cliente
            {
                Nombre = m.Nombre,
                Apellido = m.Apellido,
                Correo = m.Correo,
                Cedula = m.Cedula,
                FotoPerfil = Imagenes.Hay(m.Foto) ? Imagenes.Guardar(m.Foto, "/Content/Fotos") : m.FotoActual
            };
            int id = PedidoDatos.Registrar(cliente, SesionUsuario.Actual.IdUsuario, items);
            Session[Borrador] = new PedidoViewModel
            {
                Nombre = m.Nombre,
                Apellido = m.Apellido,
                Correo = m.Correo,
                Cedula = m.Cedula,
                Items = m.Items
            };
            return RedirectToAction("Pagar", new { id, clave = Firma(id) });
        }

        // Pago del pedido (simulado: no hay pasarela real, se registra el metodo elegido)
        public ActionResult Pagar(int? id, string clave)
        {
            if (id == null || clave != Firma(id.Value)) return RedirectToAction("Index");
            var pedido = PedidoDatos.Obtener(id.Value);
            if (pedido == null) return RedirectToAction("Index");
            if (pedido.Pago != null) return RedirectToAction("Resumen", new { id, clave });
            ViewBag.Clave = clave;
            ViewBag.Total = PedidoDatos.Total(pedido);
            return View(pedido);
        }

        [HttpPost]
        public ActionResult Pagar(int? id, string clave, string metodo)
        {
            if (id == null || clave != Firma(id.Value)) return RedirectToAction("Index");
            var pedido = PedidoDatos.Obtener(id.Value);
            if (pedido == null) return RedirectToAction("Index");
            if (Array.IndexOf(new[] { "Efectivo", "Tarjeta", "Transferencia" }, metodo) < 0)
            {
                TempData["Error"] = "Elige un método de pago.";
                return RedirectToAction("Pagar", new { id, clave });
            }
            PedidoDatos.RegistrarPago(id.Value, metodo, PedidoDatos.Total(pedido));
            Session.Remove(Borrador);
            return RedirectToAction("Resumen", new { id, clave });
        }

        // La clave firmada evita ver pedidos ajenos cambiando el numero en la direccion
        public ActionResult Resumen(int? id, string clave)
        {
            if (id == null || clave != Firma(id.Value)) return RedirectToAction("Index");
            var pedido = PedidoDatos.Obtener(id.Value);
            if (pedido == null) return RedirectToAction("Index");
            return View(pedido);
        }

        private static string Firma(int id)
        {
            using (var hmac = new HMACSHA256(Secreto))
                return Convert.ToBase64String(hmac.ComputeHash(Encoding.UTF8.GetBytes("Resumen" + id)))
                    .Replace('+', '-').Replace('/', '_').TrimEnd('=');
        }

        private static PedidoViewModel Catalogos(PedidoViewModel m)
        {
            m.Helados = CatalogoDatos.Listar(Catalogo.Helados, null, true);
            m.Conos = CatalogoDatos.Listar(Catalogo.Conos, null, true);
            m.Extras = CatalogoDatos.Listar(Catalogo.Extras, null, true);
            return m;
        }
    }
}
