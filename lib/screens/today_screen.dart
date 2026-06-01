import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';
import 'task_detail_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<Task> _localPending = [];
  bool _reordering = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final now = DateTime.now();
    final dateStr =
        '${weekdayFullName(now.weekday)}, ${now.day} de ${monthFullName(now.month)}';

    final allToday = provider.todayTasks;
    final done = allToday.where((t) => t.isDone).toList();

    // Merged list: past-day pending + today's pending — all reorderable
    if (!_reordering) {
      _localPending = provider.pendingAndOverdueTasks;
    }

    final hasContent = _localPending.isNotEmpty || done.isNotEmpty;

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        slivers: [
          // ── Header ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _Header(
              dateStr: dateStr,
              done: provider.todayDone,
              total: provider.todayTotal,
              progress: provider.todayProgress,
            ),
          ),

          // ── Empty state ───────────────────────────────────────────────
          if (!hasContent)
            const SliverFillRemaining(child: _EmptyState()),

          // ── Pending + overdue — single reorderable list ───────────────
          if (_localPending.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Em andamento',
                trailing: const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.drag_indicator, size: 13, color: kTextMuted),
                      SizedBox(width: 3),
                      Text('arraste para reordenar',
                          style: TextStyle(fontSize: 10, color: kTextMuted)),
                    ],
                  ),
                ),
              ),
            ),
            SliverReorderableList(
              itemCount: _localPending.length,
              onReorderStart: (_) {
                HapticFeedback.selectionClick();
                setState(() => _reordering = true);
              },
              onReorderEnd: (_) => setState(() => _reordering = false),
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final moved = _localPending.removeAt(oldIndex);
                  _localPending.insert(newIndex, moved);
                });
                context.read<TaskProvider>().reorderDayTasks(
                      now,
                      _localPending.map((t) => t.id).toList(),
                    );
              },
              itemBuilder: (ctx, i) {
                final task = _localPending[i];
                return ReorderableDelayedDragStartListener(
                  key: Key(task.id),
                  index: i,
                  child: _TaskCard(task: task, dragIndex: i),
                );
              },
            ),
          ],

          // ── Done ─────────────────────────────────────────────────────
          if (done.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(title: 'Concluídas (${done.length})'),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _TaskCard(task: done[i]),
                childCount: done.length,
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TaskDetailScreen()),
        ),
        tooltip: 'Nova tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final String dateStr;
  final int done;
  final int total;
  final double progress;

  const _Header({
    required this.dateStr,
    required this.done,
    required this.total,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: kSurface,
        border: Border(bottom: BorderSide(color: kBorder, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateStr.toUpperCase(),
                      style: const TextStyle(
                        color: kTextMuted,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Meu Dia',
                      style: TextStyle(
                        color: kTextPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (total > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: kAmber,
                      ),
                    ),
                    Text(
                      '$done de $total',
                      style: const TextStyle(fontSize: 11, color: kTextMuted),
                    ),
                  ],
                ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: kSurface2,
                valueColor: const AlwaysStoppedAnimation<Color>(kAmber),
                minHeight: 3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Task Card ─────────────────────────────────────────────────────────────

class _TaskCard extends StatelessWidget {
  final Task task;
  final int? dragIndex;

  const _TaskCard({
    super.key,
    required this.task,
    this.dragIndex,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final category = provider.categoryById(task.categoryId);
    final overdue = task.isOverdue;

    return Dismissible(
      key: Key('dis_${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color: kDangerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kDanger.withOpacity(0.3), width: 0.5),
        ),
        child: const Icon(Icons.delete_outline, color: kDanger, size: 20),
      ),
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        return true;
      },
      onDismissed: (_) => provider.deleteTask(task.id),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: overdue ? kDanger.withOpacity(0.45) : kBorder,
              width: 0.5,
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Priority / overdue bar ───────────────────────────
                Container(
                  width: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: overdue ? kDanger : _priorityColor(task.priority),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(2),
                      bottomLeft: Radius.circular(2),
                    ),
                  ),
                ),

                // ── Checkbox ─────────────────────────────────────────
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    provider.toggleTask(task.id);
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: task.isDone ? kAmber : Colors.transparent,
                          border: Border.all(
                            color: task.isDone
                                ? kAmber
                                : overdue
                                    ? kDanger.withOpacity(0.6)
                                    : kBorder2,
                            width: 1.5,
                          ),
                        ),
                        child: task.isDone
                            ? const Icon(Icons.check,
                                color: kSurface, size: 13)
                            : null,
                      ),
                    ),
                  ),
                ),

                // ── Content ──────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 8, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title + overdue seal
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: task.isDone
                                      ? kTextMuted
                                      : kTextPrimary,
                                  decoration: task.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                  decorationColor: kTextMuted,
                                ),
                              ),
                            ),
                            if (overdue && !task.isDone) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: kDangerBg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: kDanger.withOpacity(0.4),
                                      width: 0.5),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.warning_amber_rounded,
                                        size: 10, color: kDanger),
                                    SizedBox(width: 3),
                                    Text(
                                      'vencida',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: kDanger,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),

                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            task.description,
                            style: const TextStyle(
                                fontSize: 11, color: kTextMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (category != null)
                              CategoryChip(category: category),
                            if (task.deadline != null)
                              DeadlineBadge(
                                  deadline: task.deadline!,
                                  isDone: task.isDone),
                          ],
                        ),
                        if (task.subTotal > 0) ...[
                          const SizedBox(height: 6),
                          SubTaskProgressBar(
                              done: task.subDone, total: task.subTotal),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── Drag handle ──────────────────────────────────────
                if (dragIndex != null)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child: Icon(Icons.drag_indicator,
                          color: kTextDim, size: 18),
                    ),
                  )
                else
                  const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _priorityColor(int p) {
    switch (p) {
      case 3:
        return kPriorityHigh;
      case 2:
        return kPriorityMed;
      case 1:
        return kPriorityLow;
      default:
        return kBorder;
    }
  }
}

// ── Empty state ───────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorder),
            ),
            child: const Icon(Icons.check_box_outline_blank,
                color: kTextDim, size: 30),
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma tarefa hoje',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: kTextMuted,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Toque em + para começar',
            style: TextStyle(fontSize: 13, color: kTextMuted),
          ),
        ],
      ),
    );
  }
}
