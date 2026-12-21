using System.ComponentModel.DataAnnotations;
using System.Text.RegularExpressions;

namespace Heladeria.Utilidades
{
    public class CedulaEcuatorianaAttribute : ValidationAttribute
    {
        public CedulaEcuatorianaAttribute()
        {
            ErrorMessage = "La cédula no es válida (10 dígitos, cédula ecuatoriana).";
        }

        public override bool IsValid(object value)
        {
            var cedula = value as string;
            return string.IsNullOrEmpty(cedula) || EsValida(cedula);
        }

        public static bool EsValida(string cedula)
        {
            if (!Regex.IsMatch(cedula, "^[0-9]{10}$")) return false;
            int provincia = int.Parse(cedula.Substring(0, 2));
            if (!(provincia >= 1 && provincia <= 24) && provincia != 30) return false;
            if (cedula[2] - '0' > 5) return false;
            int suma = 0;
            for (int i = 0; i < 9; i++)
            {
                int n = (cedula[i] - '0') * (i % 2 == 0 ? 2 : 1);
                suma += n > 9 ? n - 9 : n;
            }
            return (10 - suma % 10) % 10 == cedula[9] - '0';
        }
    }
}
