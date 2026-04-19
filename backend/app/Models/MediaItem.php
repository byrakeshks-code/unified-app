<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

class MediaItem extends Model
{
    use HasFactory;

    public const KIND_IMAGE = 'image';
    public const KIND_VIDEO = 'video';
    public const KIND_GIF = 'gif';
    public const KIND_TEXT_CARD = 'text_card';

    protected $fillable = [
        'title', 'slug', 'description', 'kind',
        'file_path', 'thumb_path', 'medium_path', 'blurhash',
        'width', 'height', 'duration_sec', 'file_size', 'mime_type',
        'meta', 'is_active', 'download_count', 'view_count',
    ];

    protected $casts = [
        'is_active' => 'bool',
        'width' => 'int',
        'height' => 'int',
        'duration_sec' => 'float',
        'file_size' => 'int',
        'meta' => 'array',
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

    public function scopeOfKind($query, string $kind)
    {
        return $query->where('kind', $kind);
    }
}
