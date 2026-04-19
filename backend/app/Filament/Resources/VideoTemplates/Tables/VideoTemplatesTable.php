<?php

namespace App\Filament\Resources\VideoTemplates\Tables;

use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;

class VideoTemplatesTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('thumbnail_path')
                    ->disk('public')
                    ->label('Thumb')
                    ->square(),
                TextColumn::make('title')
                    ->searchable()
                    ->sortable()
                    ->weight('bold')
                    ->description(fn ($record) => $record->slug),
                TextColumn::make('duration_sec')
                    ->label('Dur')
                    ->suffix('s')
                    ->sortable(),
                TextColumn::make('photo_slots')
                    ->label('Photos')
                    ->sortable(),
                TextColumn::make('aspect_ratio')->label('AR'),
                IconColumn::make('has_audio')->boolean()->label('Audio'),
                IconColumn::make('has_text')->boolean()->label('Text'),
                IconColumn::make('is_active')->boolean()->label('Active'),
                TextColumn::make('render_count')->sortable()->label('Renders'),
                TextColumn::make('created_at')->dateTime()->since()->sortable(),
            ])
            ->filters([
                TernaryFilter::make('is_active'),
                TernaryFilter::make('has_audio'),
                TernaryFilter::make('has_text'),
            ])
            ->recordActions([
                EditAction::make(),
            ])
            ->toolbarActions([
                BulkActionGroup::make([
                    DeleteBulkAction::make(),
                ]),
            ])
            ->defaultSort('created_at', 'desc');
    }
}
