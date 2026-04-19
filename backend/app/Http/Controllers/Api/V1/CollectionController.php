<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\CollectionResource;
use App\Http\Resources\MediaItemResource;
use App\Http\Resources\StickerPackResource;
use App\Http\Resources\VideoTemplateResource;
use App\Models\Collection;
use Illuminate\Http\JsonResponse;
use Illuminate\Routing\Controller;

class CollectionController extends Controller
{
    public function index(): JsonResponse
    {
        $collections = Collection::active()->current()->orderByDesc('is_featured')->paginate(20);

        return response()->json([
            'data' => CollectionResource::collection($collections),
            'meta' => ['next_cursor' => $collections->hasMorePages() ? $collections->currentPage() + 1 : null],
        ]);
    }

    public function show(string $slug): JsonResponse
    {
        $collection = Collection::active()->where('slug', $slug)->firstOrFail();

        return response()->json([
            'collection' => new CollectionResource($collection),
            'video_templates' => VideoTemplateResource::collection(
                $collection->videoTemplates()->where('is_active', true)->limit(30)->get()
            ),
            'sticker_packs' => StickerPackResource::collection(
                $collection->stickerPacks()->where('is_active', true)->with('stickers')->limit(30)->get()
            ),
            'media' => MediaItemResource::collection(
                $collection->mediaItems()->where('is_active', true)->limit(60)->get()
            ),
        ]);
    }
}
