<?php

namespace App\Jobs;

use App\Models\MediaItem;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Intervention\Image\ImageManager;
use Intervention\Image\Drivers\Gd\Driver;

class ProcessMediaItem implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;

    public function __construct(public int $mediaItemId) {}

    public function handle(): void
    {
        $item = MediaItem::find($this->mediaItemId);
        if (! $item) {
            return;
        }

        $disk = Storage::disk('public');
        if (! $disk->exists($item->file_path)) {
            Log::warning('MediaItem source missing', ['id' => $item->id, 'path' => $item->file_path]);
            return;
        }

        $item->file_size = $disk->size($item->file_path);
        $item->mime_type = $disk->mimeType($item->file_path) ?: $item->mime_type;

        if (in_array($item->kind, [MediaItem::KIND_IMAGE, MediaItem::KIND_GIF], true)) {
            $this->generateImageVariants($item, $disk);
        }

        $item->save();
    }

    private function generateImageVariants(MediaItem $item, $disk): void
    {
        try {
            $manager = new ImageManager(new Driver());
            $source = $disk->path($item->file_path);
            $image = $manager->read($source);
            $item->width = $image->width();
            $item->height = $image->height();

            $thumb = clone $image;
            $thumb->scaleDown(width: 400);
            $thumbPath = 'media-items/thumbs/'.pathinfo($item->file_path, PATHINFO_FILENAME).'.webp';
            $disk->put($thumbPath, (string) $thumb->toWebp(80));
            $item->thumb_path = $thumbPath;

            $medium = clone $image;
            $medium->scaleDown(width: 1080);
            $mediumPath = 'media-items/medium/'.pathinfo($item->file_path, PATHINFO_FILENAME).'.webp';
            $disk->put($mediumPath, (string) $medium->toWebp(82));
            $item->medium_path = $mediumPath;
        } catch (\Throwable $e) {
            Log::warning('MediaItem image processing failed', ['id' => $item->id, 'error' => $e->getMessage()]);
        }
    }
}
