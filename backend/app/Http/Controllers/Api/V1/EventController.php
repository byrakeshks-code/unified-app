<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Event;
use App\Models\MediaItem;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;

class EventController extends Controller
{
    private const TYPE_MAP = [
        'video_template' => VideoTemplate::class,
        'media_item' => MediaItem::class,
        'sticker_pack' => StickerPack::class,
    ];

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:32'],
            'subject_type' => ['nullable', 'string', 'in:video_template,media_item,sticker_pack'],
            'subject_id' => ['nullable', 'integer'],
            'payload' => ['nullable', 'array'],
        ]);

        Event::create([
            'device_id' => optional($request->user())->id,
            'name' => $data['name'],
            'subject_type' => isset($data['subject_type']) ? self::TYPE_MAP[$data['subject_type']] : null,
            'subject_id' => $data['subject_id'] ?? null,
            'payload' => $data['payload'] ?? null,
        ]);

        if (($data['subject_type'] ?? null) === 'video_template' && ($data['name'] === 'template.render')) {
            VideoTemplate::whereKey($data['subject_id'])->increment('render_count');
        }

        return response()->json(['ok' => true]);
    }
}
