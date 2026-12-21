using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Heladeria.Models;

namespace Heladeria.Datos
{
    // Un helado a registrar dentro de un pedido
    public class ItemNuevo
    {
        public string Helado { get; set; }
        public string Cono { get; set; }
        public List<string> Extras { get; set; }
    }

    public static class PedidoDatos
    {
        // Guarda cliente (o lo reutiliza por cedula), pedido, helados y extras en una sola transaccion
        public static int Registrar(Cliente c, int idUsuario, IEnumerable<ItemNuevo> items)
        {
            using (var cn = Conexion.Abrir())
            using (var tx = cn.BeginTransaction(IsolationLevel.Serializable))
            {
                // Cada usuario tiene su propio cliente; una cedula sin duenio se le adjudica al primero que la use
                object id = Conexion.Comando(cn, tx, "SELECT HECLI_CODIGO FROM HECLI_CLIEN WITH (UPDLOCK) WHERE XEUSU_CODIGO = @u", "@u", idUsuario).ExecuteScalar();
                if (id == null && c.Cedula != null)
                {
                    id = Conexion.Comando(cn, tx, "SELECT HECLI_CODIGO FROM HECLI_CLIEN WITH (UPDLOCK) WHERE HECLI_CEDULA = @c AND XEUSU_CODIGO IS NULL", "@c", c.Cedula).ExecuteScalar();
                    if (id != null)
                        Conexion.Comando(cn, tx, "UPDATE HECLI_CLIEN SET XEUSU_CODIGO = @u WHERE HECLI_CODIGO = @id", "@u", idUsuario, "@id", id).ExecuteNonQuery();
                }

                if (id == null)
                    id = Conexion.Comando(cn, tx,
                        "INSERT INTO HECLI_CLIEN (HECLI_NOMBRE, HECLI_APELLI, HECLI_CORREO, HECLI_CEDULA, HECLI_FOTO, XEUSU_CODIGO) OUTPUT INSERTED.HECLI_CODIGO VALUES (@n, @a, @e, @c, @f, @u)",
                        "@n", c.Nombre, "@a", c.Apellido, "@e", c.Correo, "@c", c.Cedula, "@f", c.FotoPerfil, "@u", idUsuario).ExecuteScalar();
                else
                    // El formulario es publico: solo completa datos vacios; la foto se reemplaza si llega una nueva
                    Conexion.Comando(cn, tx,
                        "UPDATE HECLI_CLIEN SET HECLI_NOMBRE = COALESCE(HECLI_NOMBRE, @n), HECLI_APELLI = COALESCE(HECLI_APELLI, @a), HECLI_CORREO = COALESCE(HECLI_CORREO, @e), HECLI_FOTO = COALESCE(NULLIF(@f, ''), HECLI_FOTO) WHERE HECLI_CODIGO = @id",
                        "@n", c.Nombre, "@a", c.Apellido, "@e", c.Correo, "@f", c.FotoPerfil ?? "", "@id", id).ExecuteNonQuery();

                int idPedido = (int)Conexion.Comando(cn, tx,
                    "INSERT INTO HEPED_PEDID (HECLI_CODIGO) OUTPUT INSERTED.HEPED_CODIGO VALUES (@c)", "@c", id).ExecuteScalar();

                foreach (var item in items)
                {
                    int idItem = (int)Conexion.Comando(cn, tx,
                        "INSERT INTO HEPIT_ITEM (HEPED_CODIGO, HEPIT_SABHEL, HEPIT_SABCON) OUTPUT INSERTED.HEPIT_CODIGO VALUES (@p, @h, @s)",
                        "@p", idPedido, "@h", item.Helado, "@s", item.Cono).ExecuteScalar();
                    foreach (var extra in item.Extras)
                        Conexion.Comando(cn, tx, "INSERT INTO HEPXE_PEDEX (HEPED_CODIGO, HEPIT_CODIGO, HEPXE_EXTRA) VALUES (@p, @i, @e)", "@p", idPedido, "@i", idItem, "@e", extra).ExecuteNonQuery();
                }

                tx.Commit();
                return idPedido;
            }
        }

        private const string Consulta =
            "SELECT p.HEPED_CODIGO IdPedido, p.HECLI_CODIGO IdCliente, p.HEPED_FECHA Fecha, " +
            "c.HECLI_NOMBRE Nombre, c.HECLI_APELLI Apellido, c.HECLI_CORREO Correo, c.HECLI_CEDULA Cedula, c.HECLI_FOTO FotoPerfil " +
            "FROM HEPED_PEDID p JOIN HECLI_CLIEN c ON c.HECLI_CODIGO = p.HECLI_CODIGO ";

        private static Pedido Leer(IDataRecord dr)
        {
            return new Pedido
            {
                IdPedido = (int)dr["IdPedido"],
                IdCliente = (int)dr["IdCliente"],
                Fecha = (DateTime)dr["Fecha"],
                Cliente = new Cliente
                {
                    IdCliente = (int)dr["IdCliente"],
                    Nombre = dr.Texto("Nombre"),
                    Apellido = dr.Texto("Apellido"),
                    Correo = dr.Texto("Correo"),
                    Cedula = dr.Texto("Cedula"),
                    FotoPerfil = dr.Texto("FotoPerfil")
                }
            };
        }

        private static List<PedidoExtra> Extras(int idPedido)
        {
            return Conexion.Lista(dr => new PedidoExtra
            {
                IdPedidoExtra = (int)dr["IdPedidoExtra"],
                IdPedido = idPedido,
                IdItem = dr["IdItem"] as int?,
                Extra = dr.Texto("Extra"),
                Imagen = dr.Texto("Imagen")
            }, "SELECT x.HEPXE_CODIGO IdPedidoExtra, x.HEPIT_CODIGO IdItem, x.HEPXE_EXTRA Extra, e.HEEXT_IMAGEN Imagen FROM HEPXE_PEDEX x LEFT JOIN HEEXT_EXTRA e ON e.HEEXT_NOMBRE = x.HEPXE_EXTRA WHERE x.HEPED_CODIGO = @id ORDER BY x.HEPXE_CODIGO",
            "@id", idPedido);
        }

        // Helados del pedido con su imagen y sus extras
        private static List<PedidoItem> Items(int idPedido, List<PedidoExtra> extras)
        {
            var items = Conexion.Lista(dr => new PedidoItem
            {
                IdItem = (int)dr["IdItem"],
                SaborHelado = dr.Texto("SaborHelado"),
                SaborCono = dr.Texto("SaborCono"),
                ImagenHelado = dr.Texto("ImagenHelado"),
                ImagenCono = dr.Texto("ImagenCono")
            }, "SELECT i.HEPIT_CODIGO IdItem, i.HEPIT_SABHEL SaborHelado, i.HEPIT_SABCON SaborCono, h.HESAH_IMAGEN ImagenHelado, s.HESAC_IMAGEN ImagenCono " +
               "FROM HEPIT_ITEM i LEFT JOIN HESAH_SABHE h ON h.HESAH_NOMBRE = i.HEPIT_SABHEL LEFT JOIN HESAC_SABCO s ON s.HESAC_NOMBRE = i.HEPIT_SABCON " +
               "WHERE i.HEPED_CODIGO = @id ORDER BY i.HEPIT_CODIGO", "@id", idPedido);
            foreach (var i in items) i.Extras = extras.Where(e => e.IdItem == i.IdItem).ToList();
            return items;
        }

        // Precios del menu (USD): base de cada helado con cono + cada extra
        public const decimal PrecioBase = 2.50m;
        public const decimal PrecioExtra = 0.50m;

        public static decimal Total(Pedido p) { return PrecioBase * p.Items.Count + PrecioExtra * p.Extras.Count; }

        public static Pago ObtenerPago(int idPedido)
        {
            return Conexion.Lista(dr => new Pago
            {
                IdPago = (int)dr["IdPago"],
                IdPedido = idPedido,
                Metodo = dr.Texto("Metodo"),
                Monto = (decimal)dr["Monto"],
                Estado = dr.Texto("Estado"),
                Fecha = (DateTime)dr["Fecha"]
            }, "SELECT HEPAG_CODIGO IdPago, HEPAG_METODO Metodo, HEPAG_MONTO Monto, HEPAG_ESTADO Estado, HEPAG_FECHA Fecha FROM HEPAG_PAGO WHERE HEPED_CODIGO = @id", "@id", idPedido).FirstOrDefault();
        }

        // Un pedido se paga una sola vez; devuelve false si ya estaba pagado
        public static bool RegistrarPago(int idPedido, string metodo, decimal monto)
        {
            // Al pagar, el pedido pasa al estado "Pagado" en la misma transaccion
            return Conexion.Ejecutar(
                "SET XACT_ABORT ON; BEGIN TRAN; " +
                "INSERT INTO HEPAG_PAGO (HEPED_CODIGO, HEPAG_METODO, HEPAG_MONTO) SELECT @p, @m, @t WHERE NOT EXISTS (SELECT 1 FROM HEPAG_PAGO WHERE HEPED_CODIGO = @p); " +
                "IF @@ROWCOUNT > 0 UPDATE HEPED_PEDID SET HEEPE_CODIGO = (SELECT HEEPE_CODIGO FROM HEEPE_ESTPE WHERE HEEPE_NOMBRE = 'Pagado') WHERE HEPED_CODIGO = @p; " +
                "COMMIT",
                "@p", idPedido, "@m", metodo, "@t", monto) > 0;
        }

        public static Pedido Obtener(int id)
        {
            var pedido = Conexion.Lista(Leer, Consulta + "WHERE p.HEPED_CODIGO = @id", "@id", id).FirstOrDefault();
            if (pedido != null) { Completar(pedido); pedido.Pago = ObtenerPago(id); }
            return pedido;
        }

        private static void Completar(Pedido p)
        {
            p.Extras = Extras(p.IdPedido);
            p.Items = Items(p.IdPedido, p.Extras);
        }

        public static List<Pedido> Listar(FiltroPedidos f)
        {
            var lista = Conexion.Lista(Leer, Consulta +
                "WHERE (@desde IS NULL OR p.HEPED_FECHA >= @desde) AND (@hasta IS NULL OR p.HEPED_FECHA < @hasta) " +
                "AND (@cliente IS NULL OR CONCAT(c.HECLI_NOMBRE, ' ', c.HECLI_APELLI) LIKE @cliente OR c.HECLI_CEDULA LIKE @cliente) " +
                // El filtro de helado y cono se cumple si algun helado del pedido coincide
                "AND EXISTS (SELECT 1 FROM HEPIT_ITEM i WHERE i.HEPED_CODIGO = p.HEPED_CODIGO " +
                "AND (@helado IS NULL OR i.HEPIT_SABHEL = @helado) AND (@cono IS NULL OR i.HEPIT_SABCON = @cono)) ORDER BY p.HEPED_FECHA DESC",
                "@desde", f.Desde, "@hasta", f.Hasta.HasValue ? (object)f.Hasta.Value.AddDays(1) : null,
                "@cliente", Conexion.Como(f.Cliente),
                "@helado", Vacio(f.SaborHelado), "@cono", Vacio(f.SaborCono));
            foreach (var p in lista) Completar(p);
            return lista;
        }

        public static string ExtrasDe(int idPedido)
        {
            return string.Join(", ", Extras(idPedido).Select(e => e.Extra));
        }

        private static string Vacio(string s) { return string.IsNullOrEmpty(s) ? null : s; }

        // Sabores usados alguna vez o presentes en el catalogo, para los filtros
        public static List<string> Sabores(string columna, Catalogo c)
        {
            return Conexion.Lista(dr => dr.GetString(0),
                "SELECT " + c.Nombre + " FROM " + c.Tabla + " UNION SELECT " + columna + " FROM HEPIT_ITEM ORDER BY 1");
        }

        public static bool CedulaEnUso(string cedula, int idCliente)
        {
            return (int)Conexion.Escalar("SELECT COUNT(*) FROM HECLI_CLIEN WHERE HECLI_CEDULA = @c AND HECLI_CODIGO <> @id", "@c", cedula, "@id", idCliente) > 0;
        }

        // Cedula del cliente ligado al usuario (null si aun no hizo pedidos)
        public static string CedulaDeUsuario(int idUsuario)
        {
            return Conexion.Escalar("SELECT HECLI_CEDULA FROM HECLI_CLIEN WHERE XEUSU_CODIGO = @u", "@u", idUsuario) as string;
        }

        // La cedula ya pertenece al cliente de otro usuario
        public static bool CedulaDeOtroUsuario(string cedula, int idUsuario)
        {
            return (int)Conexion.Escalar("SELECT COUNT(*) FROM HECLI_CLIEN WHERE HECLI_CEDULA = @c AND (XEUSU_CODIGO IS NULL OR XEUSU_CODIGO <> @u) AND XEUSU_CODIGO IS NOT NULL", "@c", cedula, "@u", idUsuario) > 0;
        }

        public static void ActualizarCliente(Cliente c)
        {
            Conexion.Ejecutar("UPDATE HECLI_CLIEN SET HECLI_NOMBRE = @n, HECLI_APELLI = @a, HECLI_CORREO = @e, HECLI_CEDULA = @c, HECLI_FOTO = @f WHERE HECLI_CODIGO = @id",
                "@n", c.Nombre, "@a", c.Apellido, "@e", c.Correo, "@c", c.Cedula, "@f", c.FotoPerfil, "@id", c.IdCliente);
        }
    }
}
