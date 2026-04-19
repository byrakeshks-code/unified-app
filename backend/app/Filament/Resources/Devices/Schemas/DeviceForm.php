<?php

namespace App\Filament\Resources\Devices\Schemas;

use Filament\Forms\Components\KeyValue;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;

class DeviceForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Device')
                    ->columns(2)
                    ->components([
                        TextInput::make('device_uuid')->disabled(),
                        TextInput::make('platform')->disabled(),
                        TextInput::make('app_version')->disabled(),
                        TextInput::make('os_version')->disabled(),
                        TextInput::make('model')->disabled(),
                        TextInput::make('locale')->disabled(),
                        KeyValue::make('preferences')->disabled()->columnSpanFull(),
                    ]),
            ]);
    }
}
