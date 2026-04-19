<?php

namespace App\Filament\Resources\StickerPacks\Schemas;

use App\Models\Category;
use App\Models\Collection;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

class StickerPackForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Pack')
                    ->columns(2)
                    ->components([
                        TextInput::make('name')
                            ->required()
                            ->live(onBlur: true)
                            ->afterStateUpdated(function ($state, $set, $get) {
                                $set('slug', Str::slug((string) $state));
                                if (! $get('identifier')) {
                                    $set('identifier', Str::slug((string) $state).'-'.Str::random(6));
                                }
                            }),
                        TextInput::make('slug')->required()->unique(ignoreRecord: true),
                        TextInput::make('identifier')
                            ->helperText('Unique stable ID sent to WhatsApp (cannot change after users add).')
                            ->required()
                            ->unique(ignoreRecord: true),
                        TextInput::make('publisher')->default('Unified Media App')->required(),
                        TextInput::make('publisher_email')->email(),
                        TextInput::make('publisher_website')->url(),
                        TextInput::make('privacy_policy_website')->url(),
                        TextInput::make('license_agreement_website')->url(),
                        FileUpload::make('tray_icon_path')
                            ->label('Tray icon (96×96, <50KB)')
                            ->image()
                            ->directory('sticker-packs/tray')
                            ->disk('public'),
                        Toggle::make('is_animated'),
                        Toggle::make('is_active')->default(true),
                    ]),

                Section::make('Stickers')
                    ->description('Each pack must have between 3 and 30 stickers. 512×512 WebP, static <100KB, animated <500KB.')
                    ->components([
                        Repeater::make('stickers')
                            ->relationship('stickers')
                            ->orderColumn('sort_order')
                            ->reorderable()
                            ->columns(2)
                            ->schema([
                                FileUpload::make('file_path')
                                    ->label('Sticker (.webp / .png)')
                                    ->directory('sticker-packs/stickers')
                                    ->disk('public')
                                    ->required(),
                                TextInput::make('emojis')
                                    ->label('Emojis (comma separated)')
                                    ->helperText('E.g. 😀,🎉,🥳'),
                            ])
                            ->minItems(1)
                            ->defaultItems(0),
                    ]),

                Section::make('Taxonomy')
                    ->columns(2)
                    ->components([
                        Select::make('categories')
                            ->multiple()
                            ->relationship('categories', 'name')
                            ->preload()
                            ->searchable()
                            ->options(fn () => Category::active()->pluck('name', 'id')),
                        Select::make('collections')
                            ->multiple()
                            ->relationship('collections', 'name')
                            ->preload()
                            ->searchable()
                            ->options(fn () => Collection::active()->pluck('name', 'id')),
                    ]),
            ]);
    }
}
