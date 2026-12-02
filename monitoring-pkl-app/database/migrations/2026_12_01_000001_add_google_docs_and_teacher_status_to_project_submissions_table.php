<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('project_submissions', function (Blueprint $table) {
            if (!Schema::hasColumn('project_submissions', 'google_docs_url')) {
                $table->string('google_docs_url', 1000)->nullable()->after('document_size');
            }
            if (!Schema::hasColumn('project_submissions', 'teacher_guidance_status')) {
                $table->string('teacher_guidance_status', 30)->nullable()->after('status');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('project_submissions', function (Blueprint $table) {
            $cols = [];
            if (Schema::hasColumn('project_submissions', 'google_docs_url')) {
                $cols[] = 'google_docs_url';
            }
            if (Schema::hasColumn('project_submissions', 'teacher_guidance_status')) {
                $cols[] = 'teacher_guidance_status';
            }
            if (!empty($cols)) {
                $table->dropColumn($cols);
            }
        });
    }
};
