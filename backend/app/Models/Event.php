<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\MorphTo;

class Event extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = ['device_id', 'name', 'subject_id', 'subject_type', 'payload'];

    protected $casts = [
        'payload' => 'array',
        'created_at' => 'datetime',
    ];

    public function device(): BelongsTo
    {
        return $this->belongsTo(Device::class);
    }

    public function subject(): MorphTo
    {
        return $this->morphTo();
    }
}
