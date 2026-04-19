<?php

namespace App\Filament\Widgets;

use App\Models\Device;
use App\Models\Event;
use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use Filament\Widgets\StatsOverviewWidget as BaseWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class AnalyticsOverview extends BaseWidget
{
    protected function getStats(): array
    {
        return [
            Stat::make('Devices', Device::count())
                ->description(Device::where('last_seen_at', '>=', now()->subDay())->count().' active today')
                ->color('primary'),
            Stat::make('Renders (7d)', Event::where('name', 'template.render')
                ->where('created_at', '>=', now()->subDays(7))->count())
                ->description('Video templates exported')
                ->color('success'),
            Stat::make('Downloads (7d)', Event::where('name', 'media.download')
                ->where('created_at', '>=', now()->subDays(7))->count())
                ->color('warning'),
            Stat::make('Content', VideoTemplate::active()->count().' / '.MediaItem::active()->count().' / '.StickerPack::active()->count())
                ->description('Templates / Media / Sticker packs')
                ->color('info'),
        ];
    }
}
