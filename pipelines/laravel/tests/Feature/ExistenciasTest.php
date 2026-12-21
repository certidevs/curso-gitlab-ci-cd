<?php

namespace Tests\Feature;

use Tests\TestCase;

final class ExistenciasTest extends TestCase
{
    public function test_lista_existencias_en_json(): void
    {
        $this->getJson('/api/existencias')
            ->assertOk()
            ->assertJsonCount(2)
            ->assertJsonFragment([
                'sku' => 'CHAQUETA-01',
                'nombre' => 'Chaqueta ligera',
                'unidades' => 4,
            ]);
    }
}
