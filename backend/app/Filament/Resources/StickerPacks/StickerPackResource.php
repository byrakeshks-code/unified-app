<?php

namespace App\Filament\Resources\StickerPacks;

use App\Filament\Resources\StickerPacks\Pages\CreateStickerPack;
use App\Filament\Resources\StickerPacks\Pages\EditStickerPack;
use App\Filament\Resources\StickerPacks\Pages\ListStickerPacks;
use App\Filament\Resources\StickerPacks\Schemas\StickerPackForm;
use App\Filament\Resources\StickerPacks\Tables\StickerPacksTable;
use App\Models\StickerPack;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class StickerPackResource extends Resource
{
    protected static ?string $model = StickerPack::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    public static function form(Schema $schema): Schema
    {
        return StickerPackForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return StickerPacksTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [
            //
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListStickerPacks::route('/'),
            'create' => CreateStickerPack::route('/create'),
            'edit' => EditStickerPack::route('/{record}/edit'),
        ];
    }
}
