<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\MediaItemResource;
use App\Http\Resources\StickerPackResource;
use App\Http\Resources\VideoTemplateResource;
use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;

class SearchController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $q = trim((string) $request->input('q', ''));
        $cat = $request->integer('category');
        $limitPerSection = (int) $request->integer('limit', 5);

        $templates = VideoTemplate::active();
        $media = MediaItem::active();
        $packs = StickerPack::active()->with('stickers');

        if ($q !== '') {
            $templates->where('title', 'like', "%{$q}%");
            $media->where('title', 'like', "%{$q}%");
            $packs->where('name', 'like', "%{$q}%");
        }
        if ($cat) {
            $templates->whereHas('categories', fn ($qq) => $qq->where('categories.id', $cat));
            $media->whereHas('categories', fn ($qq) => $qq->where('categories.id', $cat));
            $packs->whereHas('categories', fn ($qq) => $qq->where('categories.id', $cat));
        }

        return response()->json([
            'video_templates' => VideoTemplateResource::collection($templates->latest()->limit($limitPerSection)->get()),
            'sticker_packs' => StickerPackResource::collection($packs->latest()->limit($limitPerSection)->get()),
            'media' => MediaItemResource::collection($media->latest()->limit($limitPerSection * 4)->get()),
        ]);
    }
}
