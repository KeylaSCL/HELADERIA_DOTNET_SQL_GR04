using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    [Permiso("Usuarios/Index")]
    public class UsuariosController : Controller
    {
        public ActionResult Index(string texto, bool? estado, int? perfil)
        {
            ViewBag.Texto = texto;
            ViewBag.Estado = estado;
            ViewBag.Perfil = perfil;
            ViewBag.Perfiles = PerfilDatos.Listar();
            return View(UsuarioDatos.Listar(texto, estado, perfil));
        }

        public ActionResult Editar(int? id)
        {
            var m = new UsuarioViewModel { Habilitado = true };
            if (id.HasValue)
            {
                var u = UsuarioDatos.Obtener(id.Value);
                if (u == null) return RedirectToAction("Index");
                m = new UsuarioViewModel
                {
                    IdUsuario = u.IdUsuario, NombreUsuario = u.NombreUsuario, Nombres = u.Nombres,
                    Apellidos = u.Apellidos, Correo = u.Correo, Habilitado = u.Habilitado, FotoActual = u.FotoPerfil
                };
            }
            ViewBag.Perfiles = PerfilDatos.Listar();
            return View(m);
        }

        [HttpPost]
        public ActionResult Editar(UsuarioViewModel m)
        {
            bool nuevo = m.IdUsuario == 0;
            if (ModelState.IsValidField("NombreUsuario") && UsuarioDatos.ExisteNombre(m.NombreUsuario, m.IdUsuario))
                ModelState.AddModelError("NombreUsuario", "Ese nombre de usuario ya existe.");
            if (nuevo && Claves.Debilidad(m.Clave) != null) ModelState.AddModelError("Clave", Claves.Debilidad(m.Clave));
            if (!nuevo && !m.Habilitado && Impedimento(m.IdUsuario) != null) ModelState.AddModelError("", Impedimento(m.IdUsuario));
            if (Imagenes.Hay(m.Foto) && Imagenes.Error(m.Foto) != null) ModelState.AddModelError("Foto", Imagenes.Error(m.Foto));
            if (!ModelState.IsValid)
            {
                ViewBag.Perfiles = PerfilDatos.Listar();
                return View(m);
            }

            var u = new Usuario
            {
                IdUsuario = m.IdUsuario, NombreUsuario = m.NombreUsuario, Nombres = m.Nombres,
                Apellidos = m.Apellidos, Correo = m.Correo, Habilitado = m.Habilitado,
                FotoPerfil = m.QuitarFoto ? null : m.FotoActual
            };
            if (Imagenes.Hay(m.Foto)) u.FotoPerfil = Imagenes.Guardar(m.Foto, "/Content/Fotos");
            if (nuevo)
            {
                u.ClaveHash = Claves.Cifrar(m.Clave);
                int id = UsuarioDatos.Crear(u);
                int perfil = m.IdPerfil ?? PerfilDatos.Listar().First(p => p.Nombre == "Invitado").IdPerfil;
                AsignacionDatos.GuardarUsuarios(new Dictionary<int, int> { { id, perfil } });
            }
            else UsuarioDatos.Modificar(u);
            TempData["Mensaje"] = "Usuario guardado.";
            return RedirectToAction("Index");
        }

        // Nunca se borra: se activa o desactiva y se conserva el historial
        [HttpPost]
        public ActionResult CambiarEstado(int id, bool activar)
        {
            var u = UsuarioDatos.Obtener(id);
            if (!activar && Impedimento(id) != null) TempData["Error"] = Impedimento(id);
            else if (u != null)
            {
                u.Habilitado = activar;
                UsuarioDatos.Modificar(u);
                TempData["Mensaje"] = activar ? "Usuario activado." : "Usuario desactivado.";
            }
            return RedirectToAction("Index");
        }

        private static string Impedimento(int id)
        {
            if (id == SesionUsuario.Actual.IdUsuario) return "No puede desactivar su propia cuenta.";
            if (UsuarioDatos.OtrosAdministradores(id) == 0) return "Debe quedar al menos un administrador habilitado.";
            return null;
        }
    }
}
