<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

class VideoTemplate extends Model
{
    use HasFactory;

    protected $fillable = [
        'title', 'slug', 'description', 'duration_sec', 'photo_slots', 'aspect_ratio',
        'preview_video_path', 'thumbnail_path', 'blurhash',
        'timeline_json_path', 'bundle_zip_path', 'download_size_bytes', 'bundle_sha256',
        'has_audio', 'has_text', 'is_active', 'view_count', 'render_count',
    ];

    protected $casts = [
        'has_audio' => 'bool',
        'has_text' => 'bool',
        'is_active' => 'bool',
        'duration_sec' => 'int',
        'photo_slots' => 'int',
        'download_size_bytes' => 'int',
        'view_count' => 'int',
        'render_count' => 'int',
    ];

    public function categories(): MorphToMany
    {
        return $this->morphToMany(Category::class, 'categorizable');
    }

    public function collections(): MorphToMany
    {
        return $this->morphToMany(Collection::class, 'item', 'collection_items')
            ->withPivot('sort_order');
    }

    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }
}
