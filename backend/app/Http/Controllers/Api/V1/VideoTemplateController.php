<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\VideoTemplateResource;
use App\Models\Event;
use App\Models\VideoTemplate;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Facades\Storage;

class VideoTemplateController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = VideoTemplate::active()->latest();

        if ($cat = $request->integer('category')) {
            $query->whereHas('categories', fn ($q) => $q->where('categories.id', $cat));
        }
        if ($coll = $request->integer('collection')) {
            $query->whereHas('collections', fn ($q) => $q->where('collections.id', $coll));
        }
        if ($q = trim((string) $request->input('q', ''))) {
            $query->where('title', 'like', "%{$q}%");
        }

        $results = $query->cursorPaginate($request->integer('per_page', 20));

        return response()->json([
            'data' => VideoTemplateResource::collection($results),
            'meta' => [
                'next_cursor' => $results->nextCursor()?->encode(),
            ],
        ]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $template = VideoTemplate::active()->findOrFail($id);
        $template->increment('view_count');

        Event::create([
            'device_id' => optional($request->user())->id,
            'name' => 'template.view',
            'subject_type' => VideoTemplate::class,
            'subject_id' => $template->id,
        ]);

        return response()->json([
            'data' => new VideoTemplateResource($template),
        ]);
    }

    public function bundle(Request $request, int $id): JsonResponse
    {
        $template = VideoTemplate::active()->findOrFail($id);
        $device = $request->user();

        if (! $template->bundle_zip_path) {
            abort(404, 'Bundle not built yet');
        }

        $remaining = $device->remainingQuotaBytes();
        if ($template->download_size_bytes > $remaining) {
            return response()->json([
                'error' => 'quota_exceeded',
                'message' => 'Daily download quota exceeded. Try tomorrow.',
                'remaining_bytes' => $remaining,
            ], 429);
        }

        $device->forceFill([
            'daily_download_bytes' => $device->daily_download_bytes + $template->download_size_bytes,
        ])->save();

        $url = URL::temporarySignedRoute('api.v1.template-bundle.download', now()->addMinutes(10), [
            'id' => $template->id,
            'device' => $device->id,
        ]);

        Event::create([
            'device_id' => $device->id,
            'name' => 'template.bundle_request',
            'subject_type' => VideoTemplate::class,
            'subject_id' => $template->id,
        ]);

        return response()->json([
            'download_url' => $url,
            'size_bytes' => $template->download_size_bytes,
            'sha256' => $template->bundle_sha256,
            'expires_in' => 600,
        ]);
    }

    public function downloadBundle(Request $request, int $id)
    {
        if (! $request->hasValidSignature()) {
            abort(403);
        }

        $template = VideoTemplate::active()->findOrFail($id);
        $disk = Storage::disk('public');
        if (! $template->bundle_zip_path || ! $disk->exists($template->bundle_zip_path)) {
            abort(404);
        }

        return response()->file($disk->path($template->bundle_zip_path), [
            'Content-Type' => 'application/zip',
            'Content-Disposition' => 'attachment; filename="template-'.$template->id.'.zip"',
        ]);
    }
}
