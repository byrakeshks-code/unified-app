<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\StickerPackResource;
use App\Models\Event;
use App\Models\StickerPack;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;

class StickerPackController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = StickerPack::active()->with('stickers')->latest();

        if ($cat = $request->integer('category')) {
            $query->whereHas('categories', fn ($q) => $q->where('categories.id', $cat));
        }
        if ($coll = $request->integer('collection')) {
            $query->whereHas('collections', fn ($q) => $q->where('collections.id', $coll));
        }
        if ($q = trim((string) $request->input('q', ''))) {
            $query->where('name', 'like', "%{$q}%");
        }

        $results = $query->cursorPaginate($request->integer('per_page', 15));

        return response()->json([
            'data' => StickerPackResource::collection($results),
            'meta' => ['next_cursor' => $results->nextCursor()?->encode()],
        ]);
    }

    public function show(Request $request, string $identifier): JsonResponse
    {
        $pack = StickerPack::active()->where('identifier', $identifier)->with('stickers')->firstOrFail();

        Event::create([
            'device_id' => optional($request->user())->id,
            'name' => 'sticker_pack.view',
            'subject_type' => StickerPack::class,
            'subject_id' => $pack->id,
        ]);

        return response()->json(['data' => new StickerPackResource($pack)]);
    }

    public function added(Request $request, string $identifier): JsonResponse
    {
        $pack = StickerPack::active()->where('identifier', $identifier)->firstOrFail();
        $pack->increment('download_count');

        Event::create([
            'device_id' => optional($request->user())->id,
            'name' => 'sticker_pack.added',
            'subject_type' => StickerPack::class,
            'subject_id' => $pack->id,
        ]);

        return response()->json(['ok' => true]);
    }
}
