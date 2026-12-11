<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('items', function (Blueprint $table) {
            $table->text('ingredients')->nullable();
            $table->json('allergens')->nullable();
            $table->unsignedSmallInteger('calories')->nullable();
            $table->boolean('info_draft')->default(false);
        });
    }

    public function down(): void
    {
        Schema::table('items', function (Blueprint $table) {
            $table->dropColumn(['ingredients', 'allergens', 'calories', 'info_draft']);
        });
    }
};
