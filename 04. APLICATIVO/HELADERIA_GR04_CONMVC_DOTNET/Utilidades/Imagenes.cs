using System;
using System.IO;
using System.Web;
using System.Web.Hosting;

namespace Heladeria.Utilidades
{
    public static class Imagenes
    {
        private const int Maximo = 5 * 1024 * 1024;

        public static bool Hay(HttpPostedFileBase archivo)
        {
            return archivo != null && archivo.ContentLength > 0;
        }

        // Devuelve el motivo del rechazo, o null si la imagen es aceptable
        public static string Error(HttpPostedFileBase archivo)
        {
            if (archivo.ContentLength > Maximo) return "La imagen no debe superar los 5 MB.";
            var extension = Path.GetExtension(archivo.FileName).ToLowerInvariant();
            var inicio = new byte[4];
            archivo.InputStream.Position = 0;
            archivo.InputStream.Read(inicio, 0, 4);
            archivo.InputStream.Position = 0;
            bool jpg = inicio[0] == 0xFF && inicio[1] == 0xD8;
            bool png = inicio[0] == 0x89 && inicio[1] == 0x50 && inicio[2] == 0x4E && inicio[3] == 0x47;
            if ((jpg && (extension == ".jpg" || extension == ".jpeg")) || (png && extension == ".png")) return null;
            return "La imagen debe ser un archivo JPG o PNG.";
        }

        // Guarda con un nombre generado y devuelve la ruta virtual
        public static string Guardar(HttpPostedFileBase archivo, string carpeta)
        {
            var nombre = Guid.NewGuid().ToString("N") + Path.GetExtension(archivo.FileName).ToLowerInvariant();
            var fisica = HostingEnvironment.MapPath("~" + carpeta);
            Directory.CreateDirectory(fisica);
            archivo.SaveAs(Path.Combine(fisica, nombre));
            return carpeta + "/" + nombre;
        }
    }
}
