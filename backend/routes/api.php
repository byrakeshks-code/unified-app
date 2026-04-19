<?php

use App\Http\Controllers\Api\V1\CategoryController;
use App\Http\Controllers\Api\V1\CollectionController;
use App\Http\Controllers\Api\V1\DeviceController;
use App\Http\Controllers\Api\V1\EventController;
use App\Http\Controllers\Api\V1\HomeController;
use App\Http\Controllers\Api\V1\MediaController;
use App\Http\Controllers\Api\V1\SearchController;
use App\Http\Controllers\Api\V1\StickerPackController;
use App\Http\Controllers\Api\V1\VideoTemplateController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Anonymous device registration (public).
    Route::post('devices', [DeviceController::class, 'register'])->name('api.v1.devices.register');

    // Public read-only signed bundle download (hit by the mobile client directly).
    Route::get('video-templates/{id}/download', [VideoTemplateController::class, 'downloadBundle'])
        ->name('api.v1.template-bundle.download');

    // Authenticated (Sanctum device token) endpoints.
    Route::middleware('auth:sanctum')->group(function () {
        Route::get('devices/me', [DeviceController::class, 'me']);
        Route::put('devices/preferences', [DeviceController::class, 'updatePreferences']);

        Route::get('home', HomeController::class)->name('api.v1.home');
        Route::get('categories', [CategoryController::class, 'index']);

        Route::get('collections', [CollectionController::class, 'index']);
        Route::get('collections/{slug}', [CollectionController::class, 'show']);

        Route::get('video-templates', [VideoTemplateController::class, 'index']);
        Route::get('video-templates/{id}', [VideoTemplateController::class, 'show'])->whereNumber('id');
        Route::get('video-templates/{id}/bundle', [VideoTemplateController::class, 'bundle'])->whereNumber('id');

        Route::get('media', [MediaController::class, 'index']);
        Route::get('media/{id}', [MediaController::class, 'show'])->whereNumber('id');
        Route::post('media/{id}/download', [MediaController::class, 'download'])->whereNumber('id');

        Route::get('sticker-packs', [StickerPackController::class, 'index']);
        Route::get('sticker-packs/{identifier}', [StickerPackController::class, 'show']);
        Route::post('sticker-packs/{identifier}/added', [StickerPackController::class, 'added']);

        Route::get('search', SearchController::class);

        Route::post('events', [EventController::class, 'store']);
    });
});
