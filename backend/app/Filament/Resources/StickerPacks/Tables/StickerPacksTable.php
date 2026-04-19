<?php

namespace App\Filament\Resources\StickerPacks\Tables;

use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;

class StickerPacksTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('tray_icon_path')->disk('public')->square()->label('Tray'),
                TextColumn::make('name')->searchable()->sortable()->weight('bold'),
                TextColumn::make('identifier')->copyable()->toggleable(),
                TextColumn::make('stickers_count')->counts('stickers')->label('#'),
                IconColumn::make('is_animated')->boolean()->label('Anim'),
                IconColumn::make('is_active')->boolean(),
                TextColumn::make('download_count')->label('DL')->sortable(),
                TextColumn::make('created_at')->dateTime()->since(),
            ])
            ->filters([
                TernaryFilter::make('is_active'),
                TernaryFilter::make('is_animated'),
            ])
            ->recordActions([EditAction::make()])
            ->toolbarActions([
                BulkActionGroup::make([DeleteBulkAction::make()]),
            ])
            ->defaultSort('created_at', 'desc');
    }
}
