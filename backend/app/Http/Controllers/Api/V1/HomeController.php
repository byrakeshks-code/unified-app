<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\CollectionResource;
use App\Http\Resources\MediaItemResource;
use App\Http\Resources\StickerPackResource;
use App\Http\Resources\VideoTemplateResource;
use App\Models\Collection;
use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use Illuminate\Http\JsonResponse;
use Illuminate\Routing\Controller;

class HomeController extends Controller
{
    public function __invoke(): JsonResponse
    {
        $featuredCollections = Collection::active()->featured()->current()
            ->orderByDesc('is_featured')->orderByDesc('starts_at')
            ->limit(10)->get();

        $newTemplates = VideoTemplate::active()->latest()->limit(10)->get();
        $newMedia = MediaItem::active()->latest()->limit(12)->get();
        $newStickers = StickerPack::active()->with('stickers')->latest()->limit(10)->get();

        return response()->json([
            'featured_collections' => CollectionResource::collection($featuredCollections),
            'new_video_templates' => VideoTemplateResource::collection($newTemplates),
            'new_media' => MediaItemResource::collection($newMedia),
            'new_sticker_packs' => StickerPackResource::collection($newStickers),
        ]);
    }
}
