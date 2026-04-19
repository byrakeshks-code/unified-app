<?php

namespace App\Filament\Resources\VideoTemplates\Schemas;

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

class VideoTemplateForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Template')
                    ->columns(2)
                    ->components([
                        TextInput::make('title')
                            ->required()
                            ->live(onBlur: true)
                            ->afterStateUpdated(fn ($state, $set) => $set('slug', Str::slug((string) $state))),
                        TextInput::make('slug')
                            ->required()
                            ->unique(ignoreRecord: true),
                        Textarea::make('description')
                            ->rows(2)
                            ->columnSpanFull(),
                        TextInput::make('duration_sec')
                            ->label('Duration (seconds)')
                            ->numeric()
                            ->required(),
                        TextInput::make('photo_slots')
                            ->label('Photo slots (# of photos the user picks)')
                            ->numeric()
                            ->minValue(1)
                            ->maxValue(20)
                            ->required(),
                        Select::make('aspect_ratio')
                            ->options([
                                '9:16' => 'Portrait 9:16',
                                '1:1' => 'Square 1:1',
                                '16:9' => 'Landscape 16:9',
                                '4:5' => 'Portrait 4:5',
                            ])
                            ->default('9:16')
                            ->required(),
                        Toggle::make('is_active')->default(true),
                    ]),

                Section::make('Assets')
                    ->columns(2)
                    ->components([
                        FileUpload::make('thumbnail_path')
                            ->label('Thumbnail (JPG/PNG)')
                            ->image()
                            ->directory('video-templates/thumbnails')
                            ->disk('public'),
                        FileUpload::make('preview_video_path')
                            ->label('Preview video (MP4)')
                            ->acceptedFileTypes(['video/mp4'])
                            ->directory('video-templates/previews')
                            ->disk('public'),
                        FileUpload::make('timeline_json_path')
                            ->label('Timeline JSON')
                            ->acceptedFileTypes(['application/json', 'text/plain'])
                            ->directory('video-templates/timelines')
                            ->disk('public'),
                        FileUpload::make('bundle_zip_path')
                            ->label('Template bundle (.zip)')
                            ->acceptedFileTypes(['application/zip', 'application/x-zip-compressed'])
                            ->directory('video-templates/bundles')
                            ->disk('public')
                            ->helperText('Contains timeline.json + assets/ (audio and font are optional).'),
                    ]),

                Section::make('Capabilities')
                    ->columns(2)
                    ->components([
                        Toggle::make('has_audio')
                            ->label('Has audio track')
                            ->helperText('Leave off for silent templates.'),
                        Toggle::make('has_text')
                            ->label('Has text overlays')
                            ->helperText('Leave off if no text/font is used.'),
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
