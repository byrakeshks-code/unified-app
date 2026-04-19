<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class VideoTemplateResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'type' => 'video_template',
            'id' => $this->id,
            'title' => $this->title,
            'slug' => $this->slug,
            'description' => $this->description,
            'duration_sec' => $this->duration_sec,
            'photo_slots' => $this->photo_slots,
            'aspect_ratio' => $this->aspect_ratio,
            'has_audio' => (bool) $this->has_audio,
            'has_text' => (bool) $this->has_text,
            'thumbnail_url' => $this->thumbnail_path ? Storage::disk('public')->url($this->thumbnail_path) : null,
            'preview_video_url' => $this->preview_video_path ? Storage::disk('public')->url($this->preview_video_path) : null,
            'blurhash' => $this->blurhash,
            'download_size_bytes' => $this->download_size_bytes,
        ];
    }
}
