<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Laravel\Sanctum\HasApiTokens;

class Device extends Model
{
    use HasApiTokens;

    protected $fillable = [
        'device_uuid', 'platform', 'app_version', 'os_version', 'model',
        'locale', 'preferences', 'daily_download_bytes', 'daily_download_date', 'last_seen_at',
    ];

    protected $casts = [
        'preferences' => 'array',
        'daily_download_bytes' => 'int',
        'daily_download_date' => 'date',
        'last_seen_at' => 'datetime',
    ];

    public function events(): HasMany
    {
        return $this->hasMany(Event::class);
    }

    public function touchSeen(): void
    {
        $this->forceFill(['last_seen_at' => now()])->save();
    }

    public function resetDailyQuotaIfNeeded(): void
    {
        $today = now()->toDateString();
        if ($this->daily_download_date?->toDateString() !== $today) {
            $this->forceFill([
                'daily_download_bytes' => 0,
                'daily_download_date' => $today,
            ])->save();
        }
    }

    public function dailyQuotaBytes(): int
    {
        return (int) config('app.daily_download_quota_bytes', 500 * 1024 * 1024);
    }

    public function remainingQuotaBytes(): int
    {
        $this->resetDailyQuotaIfNeeded();

        return max(0, $this->dailyQuotaBytes() - $this->daily_download_bytes);
    }
}
