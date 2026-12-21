using System.Linq;
using System.Text;
using System.Web;
using System.Web.Mvc;

namespace Heladeria.Utilidades
{
    // El menu se dibuja a partir de las opciones guardadas en la sesion (grupo, categoria, opcion)
    public static class MenuHtml
    {
        public static IHtmlString Dibujar(UrlHelper url)
        {
            var usuario = SesionUsuario.Actual;
            var html = new StringBuilder("<nav class=\"menu-admin\"><ul>");
            foreach (var grupo in usuario.Opciones.GroupBy(o => o.Grupo))
            {
                html.Append("<li><button type=\"button\">" + HttpUtility.HtmlEncode(grupo.Key) + " ▾</button><div class=\"submenu\">");
                foreach (var categoria in grupo.GroupBy(o => o.Categoria))
                {
                    if (categoria.Key != null) html.Append("<span class=\"categoria\">" + HttpUtility.HtmlEncode(categoria.Key) + "</span>");
                    foreach (var o in categoria)
                        html.Append("<a href=\"" + url.Content("~/" + o.Ruta) + "\"" + (o.NuevaPestana ? " target=\"_blank\"" : "") + ">" +
                                    HttpUtility.HtmlEncode(o.Nombre) + "</a>");
                }
                html.Append("</div></li>");
            }
            return new HtmlString(html.Append("</ul></nav>").ToString());
        }
    }
}
