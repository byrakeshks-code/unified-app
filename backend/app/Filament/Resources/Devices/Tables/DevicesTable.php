<?php

namespace App\Filament\Resources\Devices\Tables;

use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;

class DevicesTable
{
    public static function configure(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('device_uuid')->copyable()->limit(12),
                TextColumn::make('platform')->badge(),
                TextColumn::make('app_version'),
                TextColumn::make('locale'),
                TextColumn::make('model')->toggleable(),
                TextColumn::make('last_seen_at')->dateTime()->since()->sortable(),
                TextColumn::make('created_at')->dateTime()->since()->sortable(),
            ])
            ->defaultSort('last_seen_at', 'desc');
    }
}
