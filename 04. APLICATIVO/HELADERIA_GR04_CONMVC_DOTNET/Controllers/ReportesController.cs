using System;
using System.Data;
using System.Linq;
using System.Web.Mvc;
using Microsoft.Reporting.WebForms;
using Heladeria.Datos;
using Heladeria.Models;
using Heladeria.Utilidades;

namespace Heladeria.Controllers
{
    public class ReportesController : Controller
    {
        // Cada opcion del menu abre directamente el PDF. Los filtros llegan desde la pantalla de Pedidos
        [Permiso("Reportes/Pedidos")]
        public ActionResult Pedidos(FiltroPedidos filtro)
        {
            var tabla = new DataTable();
            foreach (var columna in new[] { "Numero", "Fecha", "Cliente", "Cedula", "Helado", "Cono", "Extras" }) tabla.Columns.Add(columna);
            foreach (var p in PedidoDatos.Listar(filtro).OrderBy(x => x.Fecha))
                tabla.Rows.Add(p.IdPedido, p.Fecha.ToString("dd/MM/yyyy HH:mm"), (p.Cliente.Nombre + " " + p.Cliente.Apellido).Trim(),
                    p.Cliente.Cedula, p.SaborHelado, p.SaborCono, PedidoDatos.ExtrasDe(p.IdPedido));
            var detalle = "Desde: " + Fecha(filtro.Desde) + "   Hasta: " + Fecha(filtro.Hasta) +
                          "   Helado: " + Todos(filtro.SaborHelado) + "   Cono: " + Todos(filtro.SaborCono) +
                          "   Cliente: " + Todos(filtro.Cliente);
            return Pdf("Pedidos.rdlc", tabla, detalle);
        }

        [Permiso("Reportes/Clientes")]
        public ActionResult Clientes()
        {
            return Pdf("Clientes.rdlc", ReporteDatos.Clientes(), "Todos los clientes");
        }

        [Permiso("Reportes/Menu")]
        public ActionResult Menu()
        {
            return Pdf("Menu.rdlc", ReporteDatos.Menu(), "Catálogo completo");
        }

        [Permiso("Reportes/ResumenSabor")]
        public ActionResult ResumenSabor()
        {
            return Pdf("ResumenSabor.rdlc", ReporteDatos.Resumen(), "Todos los pedidos");
        }

        private static string Fecha(DateTime? f) { return f.HasValue ? f.Value.ToString("dd/MM/yyyy") : "todas"; }

        private static string Todos(string s) { return string.IsNullOrEmpty(s) ? "todos" : s; }

        private ActionResult Pdf(string archivo, DataTable datos, string detalle)
        {
            using (var reporte = new LocalReport())
            {
                reporte.ReportPath = Server.MapPath("~/Reportes/" + archivo);
                reporte.DataSources.Add(new ReportDataSource("Datos", datos));
                reporte.SetParameters(new[]
                {
                    new ReportParameter("Usuario", SesionUsuario.Actual.NombreCompleto),
                    new ReportParameter("Detalle", detalle)
                });
                return File(reporte.Render("PDF"), "application/pdf");
            }
        }
    }
}
