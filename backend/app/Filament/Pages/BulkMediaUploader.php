<?php

namespace App\Filament\Pages;

use App\Jobs\ProcessMediaItem;
use App\Models\Category;
use App\Models\Collection;
use App\Models\MediaItem;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Concerns\InteractsWithForms;
use Filament\Forms\Contracts\HasForms;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class BulkMediaUploader extends Page implements HasForms
{
    use InteractsWithForms;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCloudArrowUp;

    protected static ?string $navigationLabel = 'Bulk media upload';

    protected static ?string $title = 'Bulk media upload';

    protected string $view = 'filament.pages.bulk-media-uploader';

    public ?array $data = [];

    public function mount(): void
    {
        $this->form->fill();
    }

    public function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Files')
                    ->description('Drag & drop many files. Kind is auto-detected from MIME type. Images/videos/gifs/text_cards.')
                    ->components([
                        FileUpload::make('files')
                            ->label('Files')
                            ->multiple()
                            ->directory('media-items/original')
                            ->disk('public')
                            ->preserveFilenames()
                            ->acceptedFileTypes([
                                'image/jpeg', 'image/png', 'image/webp', 'image/gif',
                                'video/mp4', 'video/webm', 'video/quicktime',
                            ])
                            ->required(),
                    ]),
                Section::make('Taxonomy (applied to all uploaded items)')
                    ->columns(2)
                    ->components([
                        Select::make('category_ids')
                            ->label('Categories')
                            ->multiple()
                            ->searchable()
                            ->options(fn () => Category::active()->pluck('name', 'id')),
                        Select::make('collection_ids')
                            ->label('Collections')
                            ->multiple()
                            ->searchable()
                            ->options(fn () => Collection::active()->pluck('name', 'id')),
                    ]),
            ])
            ->statePath('data');
    }

    protected function getFormActions(): array
    {
        return [
            Action::make('import')
                ->label('Import '.($this->data['files'] ? count((array) $this->data['files']) : 'files'))
                ->icon('heroicon-o-check')
                ->submit('submit'),
        ];
    }

    public function submit(): void
    {
        $data = $this->form->getState();
        $files = (array) ($data['files'] ?? []);
        $categoryIds = (array) ($data['category_ids'] ?? []);
        $collectionIds = (array) ($data['collection_ids'] ?? []);
        $created = 0;

        DB::transaction(function () use ($files, $categoryIds, $collectionIds, &$created) {
            foreach ($files as $path) {
                $basename = pathinfo($path, PATHINFO_FILENAME);
                $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
                $kind = match (true) {
                    in_array($ext, ['mp4', 'webm', 'mov']) => MediaItem::KIND_VIDEO,
                    $ext === 'gif' => MediaItem::KIND_GIF,
                    in_array($ext, ['jpg', 'jpeg', 'png', 'webp']) => MediaItem::KIND_IMAGE,
                    default => MediaItem::KIND_IMAGE,
                };

                $item = MediaItem::create([
                    'title' => Str::of($basename)->replace(['_', '-'], ' ')->title(),
                    'slug' => Str::slug($basename).'-'.Str::random(5),
                    'kind' => $kind,
                    'file_path' => $path,
                    'mime_type' => null,
                    'is_active' => true,
                ]);

                if ($categoryIds) {
                    $item->categories()->sync($categoryIds);
                }
                if ($collectionIds) {
                    foreach ($collectionIds as $cid) {
                        $item->collections()->attach($cid, ['sort_order' => 0]);
                    }
                }

                ProcessMediaItem::dispatch($item->id);
                $created++;
            }
        });

        Notification::make()
            ->title("Imported {$created} media item(s)")
            ->success()
            ->send();

        $this->form->fill();
    }
}
