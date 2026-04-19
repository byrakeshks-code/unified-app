<?php

namespace App\Filament\Resources\VideoTemplates\Pages;

use App\Filament\Resources\VideoTemplates\VideoTemplateResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditVideoTemplate extends EditRecord
{
    protected static string $resource = VideoTemplateResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
        ];
    }
}
