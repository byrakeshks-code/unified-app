<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('sticker_packs', function (Blueprint $table) {
            $table->id();
            $table->string('identifier')->unique();
            $table->string('slug')->unique();
            $table->string('name');
            $table->string('publisher')->default('Unified Media App');
            $table->string('publisher_email')->nullable();
            $table->string('publisher_website')->nullable();
            $table->string('privacy_policy_website')->nullable();
            $table->string('license_agreement_website')->nullable();
            $table->string('tray_icon_path')->nullable();
            $table->string('blurhash', 64)->nullable();
            $table->boolean('is_animated')->default(false);
            $table->boolean('is_active')->default(true);
            $table->unsignedInteger('download_count')->default(0);
            $table->timestamps();

            $table->index('is_active');
        });

        if (Schema::getConnection()->getDriverName() === 'mysql') {
            Schema::table('sticker_packs', fn (Blueprint $table) => $table->fullText(['name']));
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('sticker_packs');
    }
};
