<?php

namespace App\Filament\Widgets;

use App\Models\VideoTemplate;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget as BaseWidget;
use Illuminate\Support\Facades\DB;

class TopContentTable extends BaseWidget
{
    protected static ?int $sort = 3;

    protected int|string|array $columnSpan = 'full';

    public function table(Table $table): Table
    {
        $recent = DB::table('events')
            ->selectRaw('subject_id, count(*) as c')
            ->where('subject_type', VideoTemplate::class)
            ->where('name', 'template.render')
            ->where('created_at', '>=', now()->subDays(7))
            ->groupBy('subject_id');

        return $table
            ->heading('Top Video Templates (last 7 days)')
            ->query(
                VideoTemplate::query()
                    ->leftJoinSub($recent, 'recent_renders', 'recent_renders.subject_id', '=', 'video_templates.id')
                    ->selectRaw('video_templates.*, COALESCE(recent_renders.c, 0) as recent_renders')
                    ->orderByDesc('recent_renders')
                    ->limit(10)
            )
            ->columns([
                TextColumn::make('title')->weight('bold'),
                TextColumn::make('recent_renders')->label('Renders (7d)')->sortable(),
                TextColumn::make('view_count')->label('Views (all)'),
                TextColumn::make('render_count')->label('Renders (all)'),
            ]);
    }
}
