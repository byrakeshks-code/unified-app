<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\MorphToMany;

class StickerPack extends Model
{
    use HasFactory;

    protected $fillable = [
        'identifier', 'slug', 'name', 'publisher', 'publisher_email', 'publisher_website',
        'privacy_policy_website', 'license_agreement_website',
        'tray_icon_path', 'blurhash', 'is_animated', 'is_active', 'download_count',
    ];

    protected $casts = [
        'is_animated' => 'bool',
        'is_active' => 'bool',
    ];

    public function stickers(): HasMany
    {
        return $this->hasMany(Sticker::class)->orderBy('sort_order');
    }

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
