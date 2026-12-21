using System;
using System.Linq;
using System.Security.Cryptography;

namespace Heladeria.Utilidades
{
    // Formato: PBKDF2-SHA256$iteraciones$salt_base64$hash_base64
    public static class Claves
    {
        private const int Iteraciones = 100000;

        public static string Cifrar(string clave)
        {
            var salt = new byte[16];
            using (var azar = RandomNumberGenerator.Create()) azar.GetBytes(salt);
            return "PBKDF2-SHA256$" + Iteraciones + "$" + Convert.ToBase64String(salt) + "$" +
                   Convert.ToBase64String(Derivar(clave, salt, Iteraciones));
        }

        public static bool Verificar(string clave, string guardado)
        {
            var partes = (guardado ?? "").Split('$');
            if (partes.Length != 4 || clave == null) return false;
            var esperado = Convert.FromBase64String(partes[3]);
            var calculado = Derivar(clave, Convert.FromBase64String(partes[2]), int.Parse(partes[1]));
            int diferencia = esperado.Length ^ calculado.Length;
            for (int i = 0; i < esperado.Length && i < calculado.Length; i++)
                diferencia |= esperado[i] ^ calculado[i];
            return diferencia == 0;
        }

        private static byte[] Derivar(string clave, byte[] salt, int iteraciones)
        {
            using (var kdf = new Rfc2898DeriveBytes(clave, salt, iteraciones, HashAlgorithmName.SHA256))
                return kdf.GetBytes(32);
        }

        // Devuelve el motivo del rechazo, o null si la clave es aceptable
        public static string Debilidad(string clave)
        {
            if (clave == null || clave.Length < 8 || !clave.Any(char.IsUpper) ||
                !clave.Any(char.IsLower) || !clave.Any(char.IsDigit))
                return "La contraseña debe tener al menos 8 caracteres, con mayúsculas, minúsculas y números.";
            return null;
        }
    }
}
