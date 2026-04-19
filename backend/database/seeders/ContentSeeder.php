<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Collection;
use App\Models\MediaItem;
use App\Models\Sticker;
use App\Models\StickerPack;
use App\Models\VideoTemplate;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class ContentSeeder extends Seeder
{
    public function run(): void
    {
        $festivals = Category::firstOrCreate(
            ['slug' => 'festivals'],
            ['name' => 'Festivals', 'icon' => 'sparkles', 'sort_order' => 1]
        );
        $diwali = Category::firstOrCreate(
            ['slug' => 'diwali', 'parent_id' => $festivals->id],
            ['name' => 'Diwali', 'icon' => 'fire', 'sort_order' => 1]
        );
        $birthday = Category::firstOrCreate(
            ['slug' => 'birthday'],
            ['name' => 'Birthday', 'icon' => 'cake', 'sort_order' => 2]
        );
        $kids = Category::firstOrCreate(
            ['slug' => 'kids-birthday', 'parent_id' => $birthday->id],
            ['name' => 'Kids', 'sort_order' => 1]
        );

        $diwaliBundle = Collection::firstOrCreate(
            ['slug' => 'diwali-2026'],
            [
                'name' => 'Diwali 2026',
                'description' => 'Templates, media, and stickers for Diwali 2026.',
                'is_featured' => true,
                'sort_order' => 1,
            ]
        );

        $templates = [];
        foreach (['Diwali Memories Lyrical', 'Diwali Sparkle 15s', 'Diwali Family Wishes'] as $i => $title) {
            $t = VideoTemplate::firstOrCreate(
                ['slug' => Str::slug($title)],
                [
                    'title' => $title,
                    'description' => 'Placeholder template for '.$title,
                    'duration_sec' => 15 + $i * 5,
                    'photo_slots' => 3 + $i,
                    'aspect_ratio' => '9:16',
                    'has_audio' => $i !== 2,
                    'has_text' => $i === 0,
                    'is_active' => true,
                ]
            );
            $t->categories()->syncWithoutDetaching([$diwali->id, $festivals->id]);
            $t->collections()->syncWithoutDetaching([$diwaliBundle->id]);
            $templates[] = $t;
        }

        foreach (['Diwali Wallpaper 1', 'Diwali Wallpaper 2', 'Happy Diwali GIF', 'Diwali Greeting Card'] as $i => $title) {
            $kind = match (true) {
                str_contains($title, 'GIF') => 'gif',
                str_contains($title, 'Greeting') => 'text_card',
                default => 'image',
            };
            $m = MediaItem::firstOrCreate(
                ['slug' => Str::slug($title)],
                [
                    'title' => $title,
                    'kind' => $kind,
                    'file_path' => 'media-items/placeholder.jpg',
                    'width' => 1080,
                    'height' => 1920,
                    'file_size' => 512 * 1024,
                    'is_active' => true,
                ]
            );
            $m->categories()->syncWithoutDetaching([$diwali->id]);
            $m->collections()->syncWithoutDetaching([$diwaliBundle->id]);
        }

        $packs = [];
        foreach (['Diwali Wishes', 'Diwali Fun'] as $i => $packName) {
            $pack = StickerPack::firstOrCreate(
                ['identifier' => Str::slug($packName).'-pack'],
                [
                    'slug' => Str::slug($packName),
                    'name' => $packName,
                    'publisher' => 'Unified Media App',
                    'is_animated' => $i === 1,
                    'is_active' => true,
                ]
            );
            $pack->categories()->syncWithoutDetaching([$diwali->id]);
            $pack->collections()->syncWithoutDetaching([$diwaliBundle->id]);

            if ($pack->stickers()->count() === 0) {
                for ($j = 1; $j <= 4; $j++) {
                    Sticker::create([
                        'sticker_pack_id' => $pack->id,
                        'file_path' => 'sticker-packs/placeholder.webp',
                        'emojis' => ['🪔', '✨'],
                        'sort_order' => $j,
                        'file_size' => 80 * 1024,
                    ]);
                }
            }
            $packs[] = $pack;
        }

        foreach (['Birthday Blast Lyrical', 'Birthday Cute 10s'] as $i => $title) {
            $t = VideoTemplate::firstOrCreate(
                ['slug' => Str::slug($title)],
                [
                    'title' => $title,
                    'duration_sec' => 10 + $i * 5,
                    'photo_slots' => 2,
                    'aspect_ratio' => '9:16',
                    'has_audio' => true,
                    'has_text' => false,
                    'is_active' => true,
                ]
            );
            $t->categories()->syncWithoutDetaching([$birthday->id, $kids->id]);
        }
    }
}
