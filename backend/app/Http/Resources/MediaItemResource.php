<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class MediaItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $disk = Storage::disk('public');

        return [
            'type' => 'media_item',
            'id' => $this->id,
            'title' => $this->title,
            'slug' => $this->slug,
            'kind' => $this->kind,
            'description' => $this->description,
            'file_url' => $this->file_path ? $disk->url($this->file_path) : null,
            'thumb_url' => $this->thumb_path ? $disk->url($this->thumb_path) : null,
            'medium_url' => $this->medium_path ? $disk->url($this->medium_path) : null,
            'blurhash' => $this->blurhash,
            'width' => $this->width,
            'height' => $this->height,
            'duration_sec' => $this->duration_sec,
            'file_size' => $this->file_size,
            'mime_type' => $this->mime_type,
            'meta' => $this->meta,
        ];
    }
}
