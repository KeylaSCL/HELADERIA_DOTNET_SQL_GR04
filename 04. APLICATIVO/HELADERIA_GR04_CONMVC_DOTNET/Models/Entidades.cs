using System;
using System.Collections.Generic;
using System.Linq;

namespace Heladeria.Models
{
    public class Cliente
    {
        public int IdCliente { get; set; }
        public string Nombre { get; set; }
        public string Apellido { get; set; }
        public string Correo { get; set; }
        public string Cedula { get; set; }
        public string FotoPerfil { get; set; }
    }

    public class Pago
    {
        public int IdPago { get; set; }
        public int IdPedido { get; set; }
        public string Metodo { get; set; }
        public decimal Monto { get; set; }
        public string Estado { get; set; }
        public DateTime Fecha { get; set; }
    }

    public class PedidoExtra
    {
        public int IdPedidoExtra { get; set; }
        public int IdPedido { get; set; }
        public int? IdItem { get; set; }
        public string Extra { get; set; }
        public string Imagen { get; set; }
    }

    // Un helado del pedido: sabor, cono y sus extras
    public class PedidoItem
    {
        public int IdItem { get; set; }
        public string SaborHelado { get; set; }
        public string SaborCono { get; set; }
        public string ImagenHelado { get; set; }
        public string ImagenCono { get; set; }
        public List<PedidoExtra> Extras { get; set; }

        public PedidoItem() { Extras = new List<PedidoExtra>(); }
    }

    public class Pedido
    {
        public int IdPedido { get; set; }
        public int IdCliente { get; set; }
        public DateTime Fecha { get; set; }
        public Cliente Cliente { get; set; }
        public List<PedidoItem> Items { get; set; }
        // Todos los extras del pedido (de todos los helados)
        public List<PedidoExtra> Extras { get; set; }
        public Pago Pago { get; set; }

        // Resumen para listados y reportes: "Fresa, Chocolate"
        public string SaborHelado { get { return string.Join(", ", Items.Select(i => i.SaborHelado)); } }
        public string SaborCono { get { return string.Join(", ", Items.Select(i => i.SaborCono)); } }

        public Pedido()
        {
            Cliente = new Cliente();
            Items = new List<PedidoItem>();
            Extras = new List<PedidoExtra>();
        }
    }

    // Elemento de un catalogo: sabor de helado, sabor de cono o extra
    public class ItemCatalogo
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
        public string Imagen { get; set; }
        public bool Activo { get; set; }
    }

    public class Usuario
    {
        public int IdUsuario { get; set; }
        public string NombreUsuario { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Correo { get; set; }
        public string ClaveHash { get; set; }
        public string FotoPerfil { get; set; }
        public bool Habilitado { get; set; }
        public int IdPerfil { get; set; }
        public string Perfil { get; set; }
    }

    public class Perfil
    {
        public int IdPerfil { get; set; }
        public string Nombre { get; set; }
        public string Observacion { get; set; }
        public bool EsSistema { get; set; }
        public int CantidadUsuarios { get; set; }
        public int CantidadOpciones { get; set; }
    }

    public class OpcionMenu
    {
        public int IdOpcion { get; set; }
        public string Grupo { get; set; }
        public string Categoria { get; set; }
        public string Nombre { get; set; }
        public string Ruta { get; set; }
        public bool EsComun { get; set; }
        public bool NuevaPestana { get; set; }
        public bool Asignada { get; set; }
        public bool Bloqueada { get; set; }
    }
}
