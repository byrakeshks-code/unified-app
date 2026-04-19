<?php

namespace App\Filament\Resources\MediaItems\Schemas;

use App\Models\Category;
use App\Models\Collection;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

class MediaItemForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Media')
                    ->columns(2)
                    ->components([
                        TextInput::make('title')
                            ->required()
                            ->live(onBlur: true)
                            ->afterStateUpdated(fn ($state, $set) => $set('slug', Str::slug((string) $state))),
                        TextInput::make('slug')->required()->unique(ignoreRecord: true),
                        Textarea::make('description')->rows(2)->columnSpanFull(),
                        Select::make('kind')
                            ->options([
                                'image' => 'Image',
                                'video' => 'Video',
                                'gif' => 'GIF',
                                'text_card' => 'Text card',
                            ])
                            ->required(),
                        Toggle::make('is_active')->default(true),
                        FileUpload::make('file_path')
                            ->label('File')
                            ->directory('media-items/original')
                            ->disk('public')
                            ->columnSpanFull()
                            ->required(),
                        FileUpload::make('thumb_path')
                            ->label('Thumbnail (optional)')
                            ->image()
                            ->directory('media-items/thumbs')
                            ->disk('public'),
                        FileUpload::make('medium_path')
                            ->label('Medium variant (optional)')
                            ->directory('media-items/medium')
                            ->disk('public'),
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
