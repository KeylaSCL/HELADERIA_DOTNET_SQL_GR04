using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Heladeria.Datos
{
    // Conexion central. Todas las consultas usan parametros.
    public static class Conexion
    {
        public static SqlConnection Abrir()
        {
            var cn = new SqlConnection(ConfigurationManager.ConnectionStrings["HeladeriaDB"].ConnectionString);
            cn.Open();
            return cn;
        }

        // parametros: pares "@nombre", valor
        public static SqlCommand Comando(SqlConnection cn, SqlTransaction tx, string sql, params object[] parametros)
        {
            var cmd = new SqlCommand(sql, cn, tx);
            for (int i = 0; i < parametros.Length; i += 2)
                cmd.Parameters.AddWithValue((string)parametros[i], parametros[i + 1] ?? DBNull.Value);
            return cmd;
        }

        public static int Ejecutar(string sql, params object[] parametros)
        {
            using (var cn = Abrir())
            using (var cmd = Comando(cn, null, sql, parametros))
                return cmd.ExecuteNonQuery();
        }

        public static object Escalar(string sql, params object[] parametros)
        {
            using (var cn = Abrir())
            using (var cmd = Comando(cn, null, sql, parametros))
                return cmd.ExecuteScalar();
        }

        public static List<T> Lista<T>(Func<IDataRecord, T> leer, string sql, params object[] parametros)
        {
            var lista = new List<T>();
            using (var cn = Abrir())
            using (var cmd = Comando(cn, null, sql, parametros))
            using (var dr = cmd.ExecuteReader())
                while (dr.Read()) lista.Add(leer(dr));
            return lista;
        }

        public static DataTable Tabla(string sql, params object[] parametros)
        {
            var tabla = new DataTable();
            using (var cn = Abrir())
            using (var cmd = Comando(cn, null, sql, parametros))
            using (var dr = cmd.ExecuteReader())
                tabla.Load(dr);
            return tabla;
        }

        public static string Texto(this IDataRecord dr, string campo)
        {
            var valor = dr[campo];
            return valor == DBNull.Value ? null : Convert.ToString(valor).TrimEnd();
        }

        // Texto de busqueda para LIKE, tratando los comodines como texto normal
        public static string Como(string texto)
        {
            if (string.IsNullOrWhiteSpace(texto)) return null;
            return "%" + texto.Trim().Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";
        }
    }
}
