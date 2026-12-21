namespace Brujula.Inventario;

public sealed record Existencia(string Sku, string Nombre);

public sealed class Inventario
{
    private readonly Dictionary<string, Existencia> _existencias = new(StringComparer.OrdinalIgnoreCase);

    public bool Agregar(string sku, string nombre)
    {
        var clave = sku.Trim().ToUpperInvariant();
        var etiqueta = nombre.Trim();
        if (clave.Length == 0 || etiqueta.Length == 0 || _existencias.ContainsKey(clave))
        {
            return false;
        }

        _existencias.Add(clave, new Existencia(clave, etiqueta));
        return true;
    }

    public IReadOnlyCollection<Existencia> Listar() =>
        _existencias.Values.OrderBy(item => item.Sku, StringComparer.Ordinal).ToArray();
}

public static class Program
{
    public static void Main()
    {
        var inventario = new Inventario();
        inventario.Agregar("chaqueta-01", "Chaqueta ligera");
        foreach (var item in inventario.Listar())
        {
            Console.WriteLine($"{item.Sku} — {item.Nombre}");
        }
    }
}
