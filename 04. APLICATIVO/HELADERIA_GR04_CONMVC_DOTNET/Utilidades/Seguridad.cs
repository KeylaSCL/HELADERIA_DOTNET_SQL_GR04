using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Helpers;
using System.Web.Mvc;
using Heladeria.Models;

namespace Heladeria.Utilidades
{
    public class SesionUsuario
    {
        public int IdUsuario { get; set; }
        public string NombreUsuario { get; set; }
        public string NombreCompleto { get; set; }
        public string Perfil { get; set; }
        public List<OpcionMenu> Opciones { get; set; }

        public bool Puede(string ruta)
        {
            return Opciones.Any(o => o.Ruta.Equals(ruta, StringComparison.OrdinalIgnoreCase));
        }

        public static SesionUsuario Actual
        {
            get
            {
                var contexto = HttpContext.Current;
                return contexto.Session == null ? null : contexto.Session["usuario"] as SesionUsuario;
            }
        }
    }

    // Exige sesion iniciada
    public class SesionAttribute : AuthorizeAttribute
    {
        protected override bool AuthorizeCore(HttpContextBase contexto)
        {
            return SesionUsuario.Actual != null;
        }

        protected override void HandleUnauthorizedRequest(AuthorizationContext contexto)
        {
            if (SesionUsuario.Actual == null)
            {
                contexto.Result = new RedirectResult("~/Cuenta/Login");
                return;
            }
            contexto.HttpContext.Response.StatusCode = 403;
            contexto.Result = new ViewResult { ViewName = "~/Views/Shared/Denegado.cshtml" };
        }
    }

    // Exige que el perfil tenga asignada la opcion del menu (se verifica en el servidor)
    public class PermisoAttribute : SesionAttribute
    {
        private readonly string ruta;
        public PermisoAttribute(string ruta) { this.ruta = ruta; }

        protected override bool AuthorizeCore(HttpContextBase contexto)
        {
            var usuario = SesionUsuario.Actual;
            return usuario != null && usuario.Puede(ruta);
        }
    }

    // Token antifalsificacion obligatorio en todo POST
    public class TokenEnPostAttribute : FilterAttribute, IAuthorizationFilter
    {
        public void OnAuthorization(AuthorizationContext contexto)
        {
            if (contexto.HttpContext.Request.HttpMethod == "POST") AntiForgery.Validate();
        }
    }
}
