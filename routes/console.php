<?php

use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment('Laravel 13 ready');
})->purpose('Display a basic command');
