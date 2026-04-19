<?php

namespace App\Observers;

use App\Jobs\BuildTemplateBundle;
use App\Models\VideoTemplate;

class VideoTemplateObserver
{
    public function saved(VideoTemplate $template): void
    {
        if ($template->wasChanged(['timeline_json_path', 'preview_video_path', 'thumbnail_path']) || $template->wasRecentlyCreated) {
            if ($template->timeline_json_path) {
                BuildTemplateBundle::dispatch($template->id)->afterCommit();
            }
        }
    }
}
