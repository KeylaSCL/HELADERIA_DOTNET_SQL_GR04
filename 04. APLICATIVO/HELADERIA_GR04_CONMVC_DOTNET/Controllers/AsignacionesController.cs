using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    public class AsignacionesController : Controller
    {
        [Permiso("Asignaciones/Usuarios")]
        public ActionResult Usuarios(int? perfil)
        {
            var perfiles = PerfilDatos.Listar();
            var elegido = perfiles.FirstOrDefault(p => p.IdPerfil == perfil) ?? perfiles.First();
            var usuarios = UsuarioDatos.Listar(null, null, null);
            ViewBag.Perfiles = perfiles;
            ViewBag.Elegido = elegido;
            ViewBag.Disponibles = usuarios.Where(u => u.Habilitado && u.IdPerfil != elegido.IdPerfil).ToList();
            ViewBag.Asignados = usuarios.Where(u => u.IdPerfil == elegido.IdPerfil).ToList();
            return View();
        }

        [HttpPost, Permiso("Asignaciones/Usuarios")]
        public ActionResult Usuarios(int perfil, int[] asignados)
        {
            var perfiles = PerfilDatos.Listar();
            if (!perfiles.Any(p => p.IdPerfil == perfil)) return RedirectToAction("Usuarios");
            int invitado = perfiles.First(p => p.Nombre == "Invitado").IdPerfil;
            int administrador = perfiles.First(p => p.Nombre == "Administrador").IdPerfil;
            var usuarios = UsuarioDatos.Listar(null, null, null);
            var marcados = asignados ?? new int[0];

            var cambios = new Dictionary<int, int>();
            foreach (var u in usuarios)
            {
                if (marcados.Contains(u.IdUsuario) && u.IdPerfil != perfil) cambios[u.IdUsuario] = perfil;
                // Quitarlo de un perfil lo pasa a Invitado
                else if (!marcados.Contains(u.IdUsuario) && u.IdPerfil == perfil && perfil != invitado) cambios[u.IdUsuario] = invitado;
            }

            bool quedaAdministrador = usuarios.Any(u => u.Habilitado &&
                (cambios.ContainsKey(u.IdUsuario) ? cambios[u.IdUsuario] : u.IdPerfil) == administrador);
            if (!quedaAdministrador) TempData["Error"] = "No se guardó: el sistema no puede quedarse sin un administrador habilitado.";
            else
            {
                AsignacionDatos.GuardarUsuarios(cambios);
                TempData["Mensaje"] = "Asignación guardada (" + cambios.Count + " cambios). Se aplica en el siguiente inicio de sesión.";
            }
            return RedirectToAction("Usuarios", new { perfil });
        }

        [Permiso("Asignaciones/Opciones")]
        public ActionResult Opciones(int? perfil)
        {
            var perfiles = PerfilDatos.Listar();
            var elegido = perfiles.FirstOrDefault(p => p.IdPerfil == perfil) ?? perfiles.First();
            ViewBag.Perfiles = perfiles;
            ViewBag.Elegido = elegido;
            var opciones = AsignacionDatos.Opciones(elegido.IdPerfil);
            foreach (var o in opciones) o.Bloqueada = Obligatoria(o, elegido);
            return View(opciones);
        }

        [HttpPost, Permiso("Asignaciones/Opciones")]
        public ActionResult Opciones(int perfil, int[] opciones)
        {
            var elegido = PerfilDatos.Listar().FirstOrDefault(p => p.IdPerfil == perfil);
            if (elegido == null) return RedirectToAction("Opciones");
            var todas = AsignacionDatos.Opciones(perfil);
            var marcadas = (opciones ?? new int[0]).Intersect(todas.Select(o => o.IdOpcion))
                .Union(todas.Where(o => Obligatoria(o, elegido)).Select(o => o.IdOpcion)).ToList();
            AsignacionDatos.GuardarOpciones(perfil, marcadas);
            TempData["Mensaje"] = "Permisos guardados. Se aplican en el siguiente inicio de sesión.";
            return RedirectToAction("Opciones", new { perfil });
        }

        private static bool Obligatoria(OpcionMenu o, Perfil p)
        {
            return o.EsComun || (p.Nombre == "Administrador" && (o.Ruta == "Asignaciones/Usuarios" || o.Ruta == "Asignaciones/Opciones"));
        }
    }
}
