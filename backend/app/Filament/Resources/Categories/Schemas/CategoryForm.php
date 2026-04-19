<?php

namespace App\Filament\Resources\Categories\Schemas;

use App\Models\Category;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Support\Str;

class CategoryForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Category')
                    ->columns(2)
                    ->components([
                        TextInput::make('name')
                            ->required()
                            ->live(onBlur: true)
                            ->afterStateUpdated(fn ($state, $set) => $set('slug', Str::slug((string) $state))),
                        TextInput::make('slug')
                            ->required()
                            ->unique(ignoreRecord: true),
                        Select::make('parent_id')
                            ->label('Parent category')
                            ->searchable()
                            ->options(fn () => Category::whereNull('parent_id')->pluck('name', 'id'))
                            ->nullable(),
                        TextInput::make('icon')
                            ->helperText('Material icon name or path'),
                        FileUpload::make('cover_image_path')
                            ->image()
                            ->directory('categories')
                            ->disk('public')
                            ->columnSpanFull(),
                        TextInput::make('sort_order')->numeric()->default(0),
                        Toggle::make('is_active')->default(true),
                    ]),
            ]);
    }
}
