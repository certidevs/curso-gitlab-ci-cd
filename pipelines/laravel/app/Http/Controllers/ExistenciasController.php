<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;

final class ExistenciasController
{
    public function __invoke(): JsonResponse
    {
        return response()->json([
            ['sku' => 'CHAQUETA-01', 'nombre' => 'Chaqueta ligera', 'unidades' => 4],
            ['sku' => 'CABLE-01', 'nombre' => 'Cable de montaña', 'unidades' => 12],
        ]);
    }
}
