<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

class Collection extends Model
{
    use HasFactory;

    protected $fillable = [
        'slug', 'name', 'description', 'cover_image_path',
        'starts_at', 'ends_at', 'is_featured', 'is_active', 'sort_order',
    ];

    protected $casts = [
        'starts_at' => 'datetime',
        'ends_at' => 'datetime',
        'is_featured' => 'bool',
        'is_active' => 'bool',
    ];

    public function items(): HasMany
    {
        return $this->hasMany(CollectionItem::class)->orderBy('sort_order');
    }

    public function videoTemplates(): MorphToMany
    {
        return $this->morphedByMany(VideoTemplate::class, 'item', 'collection_items')
            ->withPivot('sort_order')
            ->orderByPivot('sort_order');
    }

    public function mediaItems(): MorphToMany
    {
        return $this->morphedByMany(MediaItem::class, 'item', 'collection_items')
            ->withPivot('sort_order')
            ->orderByPivot('sort_order');
    }

    public function stickerPacks(): MorphToMany
    {
        return $this->morphedByMany(StickerPack::class, 'item', 'collection_items')
            ->withPivot('sort_order')
            ->orderByPivot('sort_order');
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    public function scopeFeatured($query)
    {
        return $query->where('is_featured', true);
    }

    public function scopeCurrent($query)
    {
        $now = now();

        return $query->where(function ($q) use ($now) {
            $q->whereNull('starts_at')->orWhere('starts_at', '<=', $now);
        })->where(function ($q) use ($now) {
            $q->whereNull('ends_at')->orWhere('ends_at', '>=', $now);
        });
    }
}
