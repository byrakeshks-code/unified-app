<?php

namespace App\Filament\Pages;

use App\Models\Collection;
use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Concerns\InteractsWithForms;
use Filament\Forms\Contracts\HasForms;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\DB;

class CollectionBuilder extends Page implements HasForms
{
    use InteractsWithForms;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquaresPlus;

    protected static ?string $navigationLabel = 'Collection builder';

    protected static ?string $title = 'Collection builder';

    protected string $view = 'filament.pages.collection-builder';

    public ?array $data = [];

    public function mount(): void
    {
        $collectionId = request()->query('collection');
        $this->form->fill([
            'collection_id' => $collectionId ? (int) $collectionId : null,
            'video_template_ids' => [],
            'media_item_ids' => [],
            'sticker_pack_ids' => [],
        ]);

        if ($collectionId && $collection = Collection::find($collectionId)) {
            $this->data['video_template_ids'] = $collection->videoTemplates()->pluck('video_templates.id')->all();
            $this->data['media_item_ids'] = $collection->mediaItems()->pluck('media_items.id')->all();
            $this->data['sticker_pack_ids'] = $collection->stickerPacks()->pluck('sticker_packs.id')->all();
        }
    }

    public function form(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make('Collection')
                    ->components([
                        Select::make('collection_id')
                            ->label('Choose a collection')
                            ->searchable()
                            ->required()
                            ->options(fn () => Collection::pluck('name', 'id')),
                    ]),
                Section::make('Video Templates')
                    ->components([
                        Select::make('video_template_ids')
                            ->label('Templates in this bundle')
                            ->multiple()
                            ->searchable()
                            ->options(fn () => VideoTemplate::active()->pluck('title', 'id')),
                    ]),
                Section::make('Media')
                    ->components([
                        Select::make('media_item_ids')
                            ->label('Media items in this bundle')
                            ->multiple()
                            ->searchable()
                            ->options(fn () => MediaItem::active()->pluck('title', 'id')),
                    ]),
                Section::make('Sticker Packs')
                    ->components([
                        Select::make('sticker_pack_ids')
                            ->label('Sticker packs in this bundle')
                            ->multiple()
                            ->searchable()
                            ->options(fn () => StickerPack::active()->pluck('name', 'id')),
                    ]),
            ])
            ->statePath('data');
    }

    protected function getFormActions(): array
    {
        return [
            Action::make('save')->label('Save bundle')->icon('heroicon-o-check')->submit('submit'),
        ];
    }

    public function submit(): void
    {
        $data = $this->form->getState();
        $collection = Collection::findOrFail($data['collection_id']);

        DB::transaction(function () use ($collection, $data) {
            $collection->items()->delete();

            $attach = function (string $type, array $ids) use ($collection) {
                foreach (array_values($ids) as $i => $id) {
                    $collection->items()->create([
                        'item_type' => $type,
                        'item_id' => $id,
                        'sort_order' => $i,
                    ]);
                }
            };

            $attach(VideoTemplate::class, (array) ($data['video_template_ids'] ?? []));
            $attach(MediaItem::class, (array) ($data['media_item_ids'] ?? []));
            $attach(StickerPack::class, (array) ($data['sticker_pack_ids'] ?? []));
        });

        Notification::make()
            ->title('Collection saved')
            ->success()
            ->send();
    }
}
