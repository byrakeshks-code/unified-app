<?php

namespace App\Jobs;

use App\Models\VideoTemplate;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use ZipArchive;

class BuildTemplateBundle implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 2;

    public function __construct(public int $templateId) {}

    public function handle(): void
    {
        $template = VideoTemplate::find($this->templateId);
        if (! $template || ! $template->timeline_json_path) {
            return;
        }

        $disk = Storage::disk('public');
        $bundleRel = "video-templates/bundles/template-{$template->id}.zip";
        $zipPath = $disk->path($bundleRel);

        @mkdir(dirname($zipPath), 0775, true);

        $zip = new ZipArchive();
        if ($zip->open($zipPath, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
            Log::error("Failed to open zip for template {$template->id}");
            return;
        }

        $files = array_filter([
            'timeline.json' => $template->timeline_json_path,
            'preview.mp4' => $template->preview_video_path,
            'thumbnail.jpg' => $template->thumbnail_path,
        ]);

        foreach ($files as $archiveName => $rel) {
            if ($disk->exists($rel)) {
                $zip->addFile($disk->path($rel), $archiveName);
            }
        }
        $zip->close();

        $size = filesize($zipPath) ?: 0;
        $sha = hash_file('sha256', $zipPath) ?: null;

        $template->update([
            'bundle_zip_path' => $bundleRel,
            'download_size_bytes' => $size,
            'bundle_sha256' => $sha,
        ]);
    }
}
