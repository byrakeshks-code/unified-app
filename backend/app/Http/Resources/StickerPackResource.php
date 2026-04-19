<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class StickerPackResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $disk = Storage::disk('public');

        return [
            'type' => 'sticker_pack',
            'id' => $this->id,
            'identifier' => $this->identifier,
            'name' => $this->name,
            'slug' => $this->slug,
            'publisher' => $this->publisher,
            'publisher_email' => $this->publisher_email,
            'publisher_website' => $this->publisher_website,
            'privacy_policy_website' => $this->privacy_policy_website,
            'license_agreement_website' => $this->license_agreement_website,
            'tray_icon_url' => $this->tray_icon_path ? $disk->url($this->tray_icon_path) : null,
            'blurhash' => $this->blurhash,
            'is_animated' => (bool) $this->is_animated,
            'stickers' => $this->whenLoaded('stickers', function () use ($disk) {
                return $this->stickers->map(fn ($s) => [
                    'id' => $s->id,
                    'file_url' => $s->file_path ? $disk->url($s->file_path) : null,
                    'emojis' => $s->emojis ?? [],
                    'file_size' => $s->file_size,
                ])->values();
            }),
        ];
    }
}
