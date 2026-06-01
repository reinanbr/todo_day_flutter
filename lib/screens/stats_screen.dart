import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';

enum StatsPeriod { week, month, all }

extension StatsPeriodExt on StatsPeriod {
  int? get days {
    switch (this) {
      case StatsPeriod.week: return 7;
      case StatsPeriod.month: return 30;
      case StatsPeriod.all: return null;
    }
  }
  String get label {
    switch (this) {
      case StatsPeriod.week: return '7d';
      case StatsPeriod.month: return '30d';
      case StatsPeriod.all: return 'Tudo';
    }
  }
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  StatsPeriod _period = StatsPeriod.all;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final first = provider.firstTaskDate;
    final sinceStr = first == null
        ? 'Sem tarefas ainda'
        : 'Desde ${first.day} ${monthName(first.month)} ${first.year} · ${provider.totalDaysSinceFirst} dias';

    return Scaffold(
      backgroundColor: kBg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverToBoxAdapter(
            child: DarkHeader(
              title: 'Estatísticas',
              subtitle: sinceStr.toUpperCase(),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: StatsPeriod.values.map((p) {
                  final active = _period == p;
                  return GestureDetector(
                    onTap: () => setState(() => _period = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: active ? kAmber : kSurface3,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: active ? kAmber : kBorder,
                            width: 0.5),
                      ),
                      child: Text(
                        p.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: active ? kSurface : kTextMuted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(
              TabBar(
                controller: _tab,
                labelColor: kAmber,
                unselectedLabelColor: kTextMuted,
                indicatorColor: kAmber,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: kBorder,
                labelStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500),
                tabs: const [
                  Tab(text: 'Visão Geral'),
                  Tab(text: 'Histórico'),
                ],
              ),
            ),
          ),
        ],
        body: provider.allTasks.isEmpty
            ? const _EmptyStats()
            : TabBarView(
                controller: _tab,
                children: [
                  _OverviewTab(period: _period),
                  _HistoryTab(period: _period),
                ],
              ),
      ),
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabDelegate(this.tabBar);
  @override double get minExtent => tabBar.preferredSize.height;
  @override double get maxExtent => tabBar.preferredSize.height;
  @override Widget build(context, __, ___) =>
      Container(color: kSurface, child: tabBar);
  @override bool shouldRebuild(_) => true;
}

// ── Overview ──────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final StatsPeriod period;
  const _OverviewTab({required this.period});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final days = period.days;
    final wdStats = provider.weekdayStatsFor(days);

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        // Summary cards
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            StatCard(
                value: '${provider.totalCompletedFor(days)}',
                label: 'Concluídas'),
            const SizedBox(width: 8),
            StatCard(
                value: '${(provider.overallRateFor(days) * 100).round()}%',
                label: 'Taxa geral'),
            const SizedBox(width: 8),
            StatCard(
                value: '${provider.currentStreak}',
                label: 'Sequência'),
            const SizedBox(width: 8),
            StatCard(
                value: '${provider.bestStreak}',
                label: 'Melhor seq.'),
          ]),
        ),

        // Heatmap
        const SectionHeader(title: 'Atividade'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _Heatmap(heatmapData: provider.heatmapData),
        ),

        // Weekday chart
        const SectionHeader(title: 'Por dia da semana'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: _WeekdayChart(stats: wdStats),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Text(
            period == StatsPeriod.all
                ? 'Acumulado desde o início.'
                : 'Últimos ${period.days} dias.',
            style: const TextStyle(fontSize: 10, color: kTextMuted),
          ),
        ),

        // Category breakdown
        const SectionHeader(title: 'Por categoria'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: _CategoryBreakdown(days: days),
        ),
      ],
    );
  }
}

// ── Heatmap ───────────────────────────────────────────────────────────────

class _Heatmap extends StatelessWidget {
  final Map<String, double> heatmapData;
  const _Heatmap({required this.heatmapData});

  Color _cellColor(double? rate) {
    if (rate == null || rate == 0) return kSurface3;
    if (rate < 0.35) return const Color(0xFF2A3010);
    if (rate < 0.6)  return const Color(0xFF4A5818);
    if (rate < 0.85) return const Color(0xFF788A28);
    return kAmber;
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    const weeksToShow = 16;
    const cellSize = 12.0;
    const gap = 3.0;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final startMonday = todayOnly.subtract(
        Duration(days: todayOnly.weekday - 1 + (weeksToShow - 1) * 7));

    final monthLabels = <int, String>{};
    final weeks = <List<DateTime?>>[];
    for (var w = 0; w < weeksToShow; w++) {
      final week = <DateTime?>[];
      for (var d = 0; d < 7; d++) {
        final date = startMonday.add(Duration(days: w * 7 + d));
        if (date.isAfter(todayOnly)) {
          week.add(null);
        } else {
          week.add(date);
          if (date.day <= 7) monthLabels[w] = monthName(date.month);
        }
      }
      weeks.add(week);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(width: 28),
            ...List.generate(weeksToShow, (w) => SizedBox(
              width: cellSize + gap,
              child: monthLabels[w] != null
                  ? Text(monthLabels[w]!,
                      style: const TextStyle(fontSize: 9, color: kTextMuted))
                  : const SizedBox.shrink(),
            )),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: ['S', 'T', 'Q', 'Q', 'S', 'S', 'D']
                  .map((d) => SizedBox(
                        width: 20,
                        height: cellSize + gap,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(d,
                              style: const TextStyle(
                                  fontSize: 9, color: kTextMuted)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(width: 8),
            Row(
              children: weeks.map((week) {
                return Column(
                  children: week.map((date) {
                    if (date == null) {
                      return const SizedBox(
                          width: cellSize + gap, height: cellSize + gap);
                    }
                    final key = _isoDate(date);
                    final rate = heatmapData[key];
                    return Padding(
                      padding: const EdgeInsets.only(right: gap, bottom: gap),
                      child: Tooltip(
                        message:
                            '$key · ${rate != null ? '${(rate * 100).round()}%' : 'sem dados'}',
                        child: Container(
                          width: cellSize,
                          height: cellSize,
                          decoration: BoxDecoration(
                            color: _cellColor(rate),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: 28),
            const Text('Menos',
                style: TextStyle(fontSize: 9, color: kTextMuted)),
            const SizedBox(width: 4),
            ...[kSurface3, const Color(0xFF2A3010), const Color(0xFF4A5818), const Color(0xFF788A28), kAmber]
                .map((c) => Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(2)),
                      ),
                    )),
            const Text('Mais',
                style: TextStyle(fontSize: 9, color: kTextMuted)),
          ],
        ),
      ],
    );
  }
}

// ── Weekday chart ─────────────────────────────────────────────────────────

class _WeekdayChart extends StatelessWidget {
  final Map<int, Map<String, int>> stats;
  const _WeekdayChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    final maxTotal = stats.values
        .map((v) => v['total']!)
        .fold(1, (a, b) => a > b ? a : b);

    return Column(
      children: List.generate(7, (i) {
        final wd = i + 1;
        final total = stats[wd]!['total']!;
        final done = stats[wd]!['done']!;
        final rate = total == 0 ? 0.0 : done / total;
        final wf = (total == 0 ? 0.0 : total / maxTotal).clamp(0.0, 1.0);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(weekdayName(wd),
                    style: const TextStyle(
                        fontSize: 11, color: kTextMuted)),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: kSurface3,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: wf,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: kAmber,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 68,
                child: Text(
                  total == 0
                      ? '—'
                      : '$done · ${(rate * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 10, color: kTextMuted),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ── Category breakdown ────────────────────────────────────────────────────

class _CategoryBreakdown extends StatelessWidget {
  final int? days;
  const _CategoryBreakdown({required this.days});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.filteredTasks(days);
    final cats = provider.categories;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: cats.map((cat) {
        final total = tasks.where((t) => t.categoryId == cat.id).length;
        final done = tasks
            .where((t) => t.categoryId == cat.id && t.isDone)
            .length;
        final rate = total == 0 ? 0.0 : done / total;
        final color = hexColor(cat.colorHex);
        return Container(
          width: (MediaQuery.of(context).size.width - 52) / 2,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kBorder, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(cat.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(cat.name,
                        style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('$done',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: color)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: rate,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text('$total tarefa${total != 1 ? 's' : ''}',
                  style: TextStyle(
                      fontSize: 10, color: color.withOpacity(0.6))),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ── History Tab ───────────────────────────────────────────────────────────

class _HistoryTab extends StatefulWidget {
  final StatsPeriod period;
  const _HistoryTab({required this.period});
  @override State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keys = context.read<TaskProvider>().summariesByMonth.keys;
      if (keys.isNotEmpty) setState(() => _expanded.add(keys.first));
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final cutoff = widget.period.days;
    final summaries = cutoff == null
        ? provider.daySummaries
        : provider.daySummaries.where((s) {
            return s.date.isAfter(
                DateTime.now().subtract(Duration(days: cutoff)));
          }).toList();

    final byMonth = <String, List<DaySummary>>{};
    for (final s in summaries) {
      final key = '${monthFullName(s.date.month)} ${s.date.year}';
      byMonth.putIfAbsent(key, () => []).add(s);
    }
    if (byMonth.isEmpty) return const _EmptyStats();

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      children: byMonth.entries.map((entry) {
        final monthLabel = entry.key;
        final days = entry.value;
        final monthDone = days.fold(0, (s, d) => s + d.done);
        final monthTotal = days.fold(0, (s, d) => s + d.total);
        final monthRate =
            monthTotal == 0 ? 0.0 : monthDone / monthTotal;
        final isExpanded = _expanded.contains(monthLabel);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: Container(
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorder, width: 0.5),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() {
                    if (isExpanded)
                      _expanded.remove(monthLabel);
                    else
                      _expanded.add(monthLabel);
                  }),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(monthLabel,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: kTextPrimary)),
                        ),
                        RateBadge(rate: monthRate),
                        const SizedBox(width: 8),
                        Text('$monthTotal',
                            style: const TextStyle(
                                fontSize: 11, color: kTextMuted)),
                        const SizedBox(width: 6),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: kTextMuted,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded) ...[
                  const Divider(height: 0.5, color: kBorder),
                  ...days.map((s) => _DayRow(summary: s)),
                ] else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Text(
                      '${days.length} dias · $monthDone concluídas',
                      style: const TextStyle(
                          fontSize: 11, color: kTextMuted),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DaySummary summary;
  const _DayRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final wd = weekdayName(summary.date.weekday);
    final detail = summary.total == 0
        ? 'Sem tarefas'
        : '${summary.done}/${summary.total}';
    final note = summary.rate == 1.0
        ? 'perfeito'
        : summary.rate < 0.3 && summary.total > 0
            ? 'difícil'
            : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text('$wd, ${summary.date.day}',
                style: const TextStyle(
                    fontSize: 11, color: kTextMuted)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Text(detail,
                    style: const TextStyle(
                        fontSize: 13, color: kTextSecondary)),
                if (note.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(note,
                      style: TextStyle(
                          fontSize: 10,
                          color: note == 'perfeito'
                              ? kSuccess
                              : kTextMuted)),
                ],
              ],
            ),
          ),
          if (summary.total > 0) RateBadge(rate: summary.rate),
        ],
      ),
    );
  }
}

class _EmptyStats extends StatelessWidget {
  const _EmptyStats();
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kBorder),
              ),
              child: const Icon(Icons.bar_chart_outlined,
                  color: kTextDim, size: 28),
            ),
            const SizedBox(height: 14),
            const Text('Sem dados ainda',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: kTextMuted)),
            const SizedBox(height: 6),
            const Text('Adicione tarefas para ver estatísticas',
                style: TextStyle(fontSize: 12, color: kTextMuted)),
          ],
        ),
      );
}
