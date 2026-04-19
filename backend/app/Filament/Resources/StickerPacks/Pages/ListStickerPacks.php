<?php

namespace App\Filament\Resources\StickerPacks\Pages;

use App\Filament\Resources\StickerPacks\StickerPackResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListStickerPacks extends ListRecords
{
    protected static string $resource = StickerPackResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}
