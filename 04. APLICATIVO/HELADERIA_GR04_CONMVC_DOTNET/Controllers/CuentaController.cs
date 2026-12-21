using System;
using System.Web;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    public class CuentaController : Controller
    {
        private const string CookieSesion = "ASP.NET_SessionId";

        public ActionResult Login()
        {
            CerrarSesion();
            return View(new LoginViewModel());
        }

        [HttpPost]
        public ActionResult Login(LoginViewModel m)
        {
            // Una sesion anterior no se reutiliza: al ingresar el identificador siempre es nuevo
            // Se mira la cabecera recibida: Request.Cookies tambien incluye las que genera el servidor
            if ((Request.Headers["Cookie"] ?? "").Contains(CookieSesion + "="))
            {
                CerrarSesion();
                return RedirectToAction("Login");
            }
            if (!ModelState.IsValid) return View(m);

            var u = UsuarioDatos.PorNombre(m.Usuario.Trim());
            if (u == null || !u.Habilitado || !Claves.Verificar(m.Clave, u.ClaveHash))
            {
                ModelState.AddModelError("", "Credenciales incorrectas o cuenta no habilitada.");
                return View(m);
            }
            Session["usuario"] = new SesionUsuario
            {
                IdUsuario = u.IdUsuario,
                NombreUsuario = u.NombreUsuario,
                NombreCompleto = u.Nombres + " " + u.Apellidos,
                Perfil = u.Perfil,
                Opciones = AsignacionDatos.MenuDe(u)
            };
            // El cliente va directo a escoger su helado y pagar; el personal entra al menu
            if (u.Perfil == "Cliente") return RedirectToAction("Index", "Heladeria");
            return RedirectToAction("Index", "Menu");
        }

        [Permiso("Cuenta/Salir")]
        public ActionResult Salir()
        {
            CerrarSesion();
            return RedirectToAction("Login");
        }

        [Permiso("Cuenta/CambiarClave")]
        public ActionResult CambiarClave()
        {
            return View(new CambioClaveViewModel());
        }

        [HttpPost, Permiso("Cuenta/CambiarClave")]
        public ActionResult CambiarClave(CambioClaveViewModel m)
        {
            var u = UsuarioDatos.Obtener(SesionUsuario.Actual.IdUsuario);
            if (ModelState.IsValid)
            {
                if (!Claves.Verificar(m.Actual, u.ClaveHash)) ModelState.AddModelError("Actual", "La contraseña actual no es correcta.");
                else if (m.Nueva == m.Actual) ModelState.AddModelError("Nueva", "La contraseña nueva debe ser distinta de la anterior.");
                else if (Claves.Debilidad(m.Nueva) != null) ModelState.AddModelError("Nueva", Claves.Debilidad(m.Nueva));
            }
            if (!ModelState.IsValid) return View(m);
            UsuarioDatos.CambiarClave(u.IdUsuario, Claves.Cifrar(m.Nueva));
            ViewBag.Mensaje = "La contraseña se cambió correctamente.";
            return View(new CambioClaveViewModel());
        }

        private void CerrarSesion()
        {
            Session.Clear();
            Session.Abandon();
            Response.Cookies.Add(new HttpCookie(CookieSesion, "") { Expires = DateTime.Now.AddYears(-1), HttpOnly = true });
        }
    }
}
