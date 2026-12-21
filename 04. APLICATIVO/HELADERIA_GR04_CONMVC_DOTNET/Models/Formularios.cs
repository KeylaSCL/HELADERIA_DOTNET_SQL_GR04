using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Web;

namespace Heladeria.Models
{
    // ViewModel del formulario publico de pedido
    public class PedidoViewModel
    {
        [StringLength(50, ErrorMessage = "El nombre admite hasta 50 caracteres.")]
        public string Nombre { get; set; }

        [StringLength(50, ErrorMessage = "El apellido admite hasta 50 caracteres.")]
        public string Apellido { get; set; }

        [EmailAddress(ErrorMessage = "El correo no tiene un formato válido.")]
        [StringLength(100, ErrorMessage = "El correo admite hasta 100 caracteres.")]
        public string Correo { get; set; }

        [Utilidades.CedulaEcuatoriana]
        public string Cedula { get; set; }

        public HttpPostedFileBase Foto { get; set; }
        public string FotoActual { get; set; }

        // Los helados del pedido (al menos uno)
        public List<ItemPedidoViewModel> Items { get; set; }

        public List<ItemCatalogo> Helados { get; set; }
        public List<ItemCatalogo> Conos { get; set; }
        public List<ItemCatalogo> Extras { get; set; }

        public PedidoViewModel() { Items = new List<ItemPedidoViewModel> { new ItemPedidoViewModel() }; }
    }

    // Un helado dentro del formulario de pedido
    public class ItemPedidoViewModel
    {
        [Required(ErrorMessage = "Seleccione un sabor de helado.")]
        public int? IdSaborHelado { get; set; }

        [Required(ErrorMessage = "Seleccione un sabor de cono.")]
        public int? IdSaborCono { get; set; }

        public int[] IdExtras { get; set; }
    }

    public class LoginViewModel
    {
        [Required(ErrorMessage = "Ingrese el usuario.")]
        public string Usuario { get; set; }

        [Required(ErrorMessage = "Ingrese la contraseña.")]
        public string Clave { get; set; }
    }

    public class CambioClaveViewModel
    {
        [Required(ErrorMessage = "Ingrese la contraseña actual.")]
        public string Actual { get; set; }

        [Required(ErrorMessage = "Ingrese la contraseña nueva.")]
        public string Nueva { get; set; }

        [Compare("Nueva", ErrorMessage = "La confirmación no coincide con la contraseña nueva.")]
        public string Confirmacion { get; set; }
    }

    public class UsuarioViewModel
    {
        public int IdUsuario { get; set; }

        [Required(ErrorMessage = "El usuario es obligatorio.")]
        [RegularExpression(@"[A-Za-z0-9._\-]{3,30}", ErrorMessage = "Usuario: de 3 a 30 letras, números, punto o guion.")]
        public string NombreUsuario { get; set; }

        [Required(ErrorMessage = "Los nombres son obligatorios.")]
        [StringLength(60)]
        public string Nombres { get; set; }

        [Required(ErrorMessage = "Los apellidos son obligatorios.")]
        [StringLength(60)]
        public string Apellidos { get; set; }

        [Required(ErrorMessage = "El correo es obligatorio.")]
        [StringLength(100)]
        [EmailAddress(ErrorMessage = "El correo no tiene un formato válido.")]
        public string Correo { get; set; }

        public string Clave { get; set; }
        public bool Habilitado { get; set; }
        public int? IdPerfil { get; set; }
        public HttpPostedFileBase Foto { get; set; }
        public string FotoActual { get; set; }
        public bool QuitarFoto { get; set; }
    }

    public class FiltroPedidos
    {
        public DateTime? Desde { get; set; }
        public DateTime? Hasta { get; set; }
        public string Cliente { get; set; }
        public string SaborHelado { get; set; }
        public string SaborCono { get; set; }
    }
}
