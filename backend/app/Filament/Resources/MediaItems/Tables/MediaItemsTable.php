<?php

namespace App\Filament\Resources\MediaItems\Tables;

use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;

class MediaItemsTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('thumb_path')->disk('public')->square()->label('Thumb'),
                TextColumn::make('title')->searchable()->sortable()->weight('bold'),
                TextColumn::make('kind')->badge()->colors([
                    'primary' => 'image',
                    'success' => 'video',
                    'warning' => 'gif',
                    'gray' => 'text_card',
                ]),
                TextColumn::make('width')->label('W')->sortable(),
                TextColumn::make('height')->label('H')->sortable(),
                TextColumn::make('duration_sec')->label('Dur')->suffix('s'),
                IconColumn::make('is_active')->boolean(),
                TextColumn::make('download_count')->label('DL')->sortable(),
                TextColumn::make('created_at')->dateTime()->since()->sortable(),
            ])
            ->filters([
                SelectFilter::make('kind')->options([
                    'image' => 'Image',
                    'video' => 'Video',
                    'gif' => 'GIF',
                    'text_card' => 'Text card',
                ]),
                TernaryFilter::make('is_active'),
            ])
            ->recordActions([EditAction::make()])
            ->toolbarActions([
                BulkActionGroup::make([DeleteBulkAction::make()]),
            ])
            ->defaultSort('created_at', 'desc');
    }
}
