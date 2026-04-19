<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\MediaItemResource;
use App\Models\Event;
use App\Models\MediaItem;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;

class MediaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = MediaItem::active()->latest();

        if ($kind = $request->string('kind')->toString()) {
            $query->where('kind', $kind);
        }
        if ($cat = $request->integer('category')) {
            $query->whereHas('categories', fn ($q) => $q->where('categories.id', $cat));
        }
        if ($coll = $request->integer('collection')) {
            $query->whereHas('collections', fn ($q) => $q->where('collections.id', $coll));
        }
        if ($q = trim((string) $request->input('q', ''))) {
            $query->where('title', 'like', "%{$q}%");
        }

        $results = $query->cursorPaginate($request->integer('per_page', 24));

        return response()->json([
            'data' => MediaItemResource::collection($results),
            'meta' => ['next_cursor' => $results->nextCursor()?->encode()],
        ]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $item = MediaItem::active()->findOrFail($id);
        $item->increment('view_count');

        Event::create([
            'device_id' => optional($request->user())->id,
            'name' => 'media.view',
            'subject_type' => MediaItem::class,
            'subject_id' => $item->id,
        ]);

        return response()->json(['data' => new MediaItemResource($item)]);
    }

    public function download(Request $request, int $id): JsonResponse
    {
        $item = MediaItem::active()->findOrFail($id);
        $device = $request->user();

        if ($item->file_size > $device->remainingQuotaBytes()) {
            return response()->json(['error' => 'quota_exceeded'], 429);
        }

        $device->forceFill([
            'daily_download_bytes' => $device->daily_download_bytes + $item->file_size,
        ])->save();

        $item->increment('download_count');

        Event::create([
            'device_id' => $device->id,
            'name' => 'media.download',
            'subject_type' => MediaItem::class,
            'subject_id' => $item->id,
        ]);

        return response()->json([
            'download_url' => \Illuminate\Support\Facades\Storage::disk('public')->url($item->file_path),
            'size_bytes' => $item->file_size,
        ]);
    }
}
