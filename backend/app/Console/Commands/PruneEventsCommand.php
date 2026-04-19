<?php

namespace App\Console\Commands;

use App\Models\Event;
use Illuminate\Console\Command;

class PruneEventsCommand extends Command
{
    protected $signature = 'events:prune {--days=90}';

    protected $description = 'Prune analytics events older than N days (default 90).';

    public function handle(): int
    {
        $days = (int) $this->option('days');
        $cutoff = now()->subDays($days);
        $deleted = Event::where('created_at', '<', $cutoff)->delete();
        $this->info("Deleted {$deleted} events older than {$days} days.");

        return self::SUCCESS;
    }
}
