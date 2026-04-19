<?php

namespace App\Observers;

use App\Jobs\ProcessStickerPack;
use App\Models\StickerPack;

class StickerPackObserver
{
    public function saved(StickerPack $pack): void
    {
        ProcessStickerPack::dispatch($pack->id)->afterCommit();
    }
}
