// Loc.cs - Idioma de la interfaz. La tabla activa la carga UI\I18n.ps1 desde Lang\*.tsv. Es estática, así que
// también la usan los gráficos y las tareas en segundo plano. Sin tabla (modo consola) todo queda en español.
using System;
using System.Collections.Generic;
using System.Globalization;

namespace CloudSpeed
{
    public static class Loc
    {
        static volatile Dictionary<string, string> map;
        static volatile Dictionary<string, string> fallback;
        static volatile CultureInfo culture = new CultureInfo("es-ES");
        public static CultureInfo Culture { get { return culture; } }

        /// <summary>Cambia de idioma. El segundo diccionario se usa si falta un texto en el primero (valenciano: catalán).</summary>
        public static void Set(Dictionary<string, string> table, Dictionary<string, string> second, string cultureName)
        {
            fallback = second; map = table;
            try { culture = new CultureInfo(cultureName); } catch (CultureNotFoundException) { culture = new CultureInfo("es-ES"); }
        }

        public static string T(string s)
        {
            if (string.IsNullOrEmpty(s)) return s;
            string r; Dictionary<string, string> m = map, f = fallback;
            if (m != null && m.TryGetValue(s, out r)) return r;
            if (f != null && f.TryGetValue(s, out r)) return r;
            return s;
        }

        /// <summary>Traduce el formato y lo rellena con los números en el formato del idioma.</summary>
        public static string F(string s, params object[] args)
        {
            return string.Format(culture, T(s), args);
        }
    }
}
