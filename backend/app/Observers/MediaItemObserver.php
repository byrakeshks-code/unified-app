<?php

namespace App\Observers;

use App\Jobs\ProcessMediaItem;
use App\Models\MediaItem;

class MediaItemObserver
{
    public function saved(MediaItem $item): void
    {
        if ($item->wasChanged('file_path') || $item->wasRecentlyCreated) {
            ProcessMediaItem::dispatch($item->id)->afterCommit();
        }
    }
}
