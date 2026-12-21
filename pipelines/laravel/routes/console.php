<?php

use Illuminate\Support\Facades\Artisan;

Artisan::command('brujula:salud', function (): void {
    $this->line('La API de existencias está preparada.');
})->purpose('Comprueba que la aplicación de ejemplo arranca.');
