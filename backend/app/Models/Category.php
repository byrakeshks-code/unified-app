<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

class Category extends Model
{
    use HasFactory;

    protected $fillable = [
        'parent_id', 'slug', 'name', 'icon', 'cover_image_path', 'sort_order', 'is_active',
    ];

    protected $casts = [
        'is_active' => 'bool',
        'sort_order' => 'int',
    ];

    public function parent(): BelongsTo
    {
        return $this->belongsTo(self::class, 'parent_id');
    }

    public function children(): HasMany
    {
        return $this->hasMany(self::class, 'parent_id')->orderBy('sort_order');
    }

    public function videoTemplates(): MorphToMany
    {
        return $this->morphedByMany(VideoTemplate::class, 'categorizable');
    }

    public function mediaItems(): MorphToMany
    {
        return $this->morphedByMany(MediaItem::class, 'categorizable');
    }

    public function stickerPacks(): MorphToMany
    {
        return $this->morphedByMany(StickerPack::class, 'categorizable');
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    public function scopeRoots($query)
    {
        return $query->whereNull('parent_id');
    }
}
