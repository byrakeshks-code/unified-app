<?php

namespace App\Filament\Resources\VideoTemplates\Pages;

use App\Filament\Resources\VideoTemplates\VideoTemplateResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListVideoTemplates extends ListRecords
{
    protected static string $resource = VideoTemplateResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}
