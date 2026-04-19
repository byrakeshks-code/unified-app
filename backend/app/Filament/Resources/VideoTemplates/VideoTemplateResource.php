<?php

namespace App\Filament\Resources\VideoTemplates;

use App\Filament\Resources\VideoTemplates\Pages\CreateVideoTemplate;
use App\Filament\Resources\VideoTemplates\Pages\EditVideoTemplate;
use App\Filament\Resources\VideoTemplates\Pages\ListVideoTemplates;
use App\Filament\Resources\VideoTemplates\Schemas\VideoTemplateForm;
use App\Filament\Resources\VideoTemplates\Tables\VideoTemplatesTable;
use App\Models\VideoTemplate;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class VideoTemplateResource extends Resource
{
    protected static ?string $model = VideoTemplate::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    public static function form(Schema $schema): Schema
    {
        return VideoTemplateForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return VideoTemplatesTable::configure($table);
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
            'index' => ListVideoTemplates::route('/'),
            'create' => CreateVideoTemplate::route('/create'),
            'edit' => EditVideoTemplate::route('/{record}/edit'),
        ];
    }
}
