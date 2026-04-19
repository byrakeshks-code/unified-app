<?php

namespace App\Filament\Resources\StickerPacks\Pages;

use App\Filament\Resources\StickerPacks\StickerPackResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditStickerPack extends EditRecord
{
    protected static string $resource = StickerPackResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
        ];
    }
}
