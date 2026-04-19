<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('video_templates', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('slug')->unique();
            $table->text('description')->nullable();
            $table->unsignedInteger('duration_sec');
            $table->unsignedTinyInteger('photo_slots');
            $table->string('aspect_ratio')->default('9:16');
            $table->string('preview_video_path')->nullable();
            $table->string('thumbnail_path')->nullable();
            $table->string('blurhash', 64)->nullable();
            $table->string('timeline_json_path')->nullable();
            $table->string('bundle_zip_path')->nullable();
            $table->unsignedBigInteger('download_size_bytes')->default(0);
            $table->char('bundle_sha256', 64)->nullable();
            $table->boolean('has_audio')->default(false);
            $table->boolean('has_text')->default(false);
            $table->boolean('is_active')->default(true);
            $table->unsignedInteger('view_count')->default(0);
            $table->unsignedInteger('render_count')->default(0);
            $table->timestamps();

            $table->index('is_active');
        });

        if (Schema::getConnection()->getDriverName() === 'mysql') {
            Schema::table('video_templates', fn (Blueprint $table) => $table->fullText(['title', 'description']));
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('video_templates');
    }
};
