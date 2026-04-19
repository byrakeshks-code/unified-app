<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('media_items', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('slug')->unique();
            $table->text('description')->nullable();
            $table->enum('kind', ['image', 'video', 'gif', 'text_card']);
            $table->string('file_path');
            $table->string('thumb_path')->nullable();
            $table->string('medium_path')->nullable();
            $table->string('blurhash', 64)->nullable();
            $table->unsignedInteger('width')->nullable();
            $table->unsignedInteger('height')->nullable();
            $table->decimal('duration_sec', 8, 2)->nullable();
            $table->unsignedBigInteger('file_size')->default(0);
            $table->string('mime_type')->nullable();
            $table->json('meta')->nullable();
            $table->boolean('is_active')->default(true);
            $table->unsignedInteger('download_count')->default(0);
            $table->unsignedInteger('view_count')->default(0);
            $table->timestamps();

            $table->index(['kind', 'is_active']);
        });

        if (Schema::getConnection()->getDriverName() === 'mysql') {
            Schema::table('media_items', fn (Blueprint $table) => $table->fullText(['title', 'description']));
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('media_items');
    }
};
