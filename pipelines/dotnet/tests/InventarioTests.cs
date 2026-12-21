using Brujula.Inventario;
using Xunit;

namespace Brujula.Inventario.Tests;

public sealed class InventarioTests
{
    [Fact]
    public void NormalizaElSkuYConservaElNombre()
    {
        var inventario = new Inventario();

        Assert.True(inventario.Agregar(" chaqueta-01 ", "Chaqueta ligera"));
        Assert.Equal(new Existencia("CHAQUETA-01", "Chaqueta ligera"), Assert.Single(inventario.Listar()));
    }

    [Fact]
    public void RechazaUnSkuDuplicadoSinAñadirOtraFila()
    {
        var inventario = new Inventario();
        inventario.Agregar("cable-01", "Cable de montaña");

        Assert.False(inventario.Agregar("CABLE-01", "Cable duplicado"));
        Assert.Single(inventario.Listar());
    }
}
