<?php

namespace App\Providers;

use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use App\Observers\MediaItemObserver;
use App\Observers\StickerPackObserver;
use App\Observers\VideoTemplateObserver;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        MediaItem::observe(MediaItemObserver::class);
        StickerPack::observe(StickerPackObserver::class);
        VideoTemplate::observe(VideoTemplateObserver::class);
    }
}
