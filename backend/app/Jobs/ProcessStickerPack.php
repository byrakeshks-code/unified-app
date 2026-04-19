<?php

namespace App\Jobs;

use App\Models\StickerPack;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

class ProcessStickerPack implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;

    public function __construct(public int $stickerPackId) {}

    public function handle(): void
    {
        $pack = StickerPack::with('stickers')->find($this->stickerPackId);
        if (! $pack) {
            return;
        }

        $disk = Storage::disk('public');
        $issues = [];

        foreach ($pack->stickers as $sticker) {
            if (! $disk->exists($sticker->file_path)) {
                $issues[] = "Missing file for sticker {$sticker->id}";
                continue;
            }

            $size = $disk->size($sticker->file_path);
            $sticker->file_size = $size;
            $sticker->save();

            $maxBytes = $pack->is_animated ? 500 * 1024 : 100 * 1024;
            if ($size > $maxBytes) {
                $issues[] = "Sticker {$sticker->id} exceeds max size ({$size}B > {$maxBytes}B)";
            }

            if (pathinfo($sticker->file_path, PATHINFO_EXTENSION) !== 'webp') {
                $this->convertToWebp($disk, $sticker->file_path);
            }
        }

        if (count($pack->stickers) < 3 || count($pack->stickers) > 30) {
            $issues[] = 'Pack must have 3-30 stickers (has '.count($pack->stickers).').';
        }

        if ($issues) {
            Log::warning('Sticker pack validation issues', ['pack' => $pack->id, 'issues' => $issues]);
        }
    }

    private function convertToWebp($disk, string $path): void
    {
        $ffmpeg = env('FFMPEG_BIN', 'ffmpeg');
        $src = $disk->path($path);
        $dst = preg_replace('/\.[^.]+$/', '.webp', $src);
        $cmd = sprintf('%s -y -i %s -vcodec libwebp -vf "scale=512:512:force_original_aspect_ratio=decrease,pad=512:512:(ow-iw)/2:(oh-ih)/2:color=0x00000000" -qscale 80 %s 2>&1',
            escapeshellcmd($ffmpeg), escapeshellarg($src), escapeshellarg($dst));
        @shell_exec($cmd);
    }
}
