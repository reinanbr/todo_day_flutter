import 'package:flutter/material.dart';
import '../models/category.dart';
import '../utils/theme.dart';

// ── Category Chip ─────────────────────────────────────────────────────────

class CategoryChip extends StatelessWidget {
  final TaskCategory category;
  const CategoryChip({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final fg = hexColor(category.colorHex);
    final bg = hexColorBg(category.colorHex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: fg.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(category.icon, style: const TextStyle(fontSize: 10)),
          const SizedBox(width: 4),
          Text(
            category.name,
            style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ── Rate Badge ────────────────────────────────────────────────────────────

class RateBadge extends StatelessWidget {
  final double rate;
  const RateBadge({super.key, required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: rateBgColor(rate),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: rateColor(rate).withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        '${(rate * 100).round()}%',
        style: TextStyle(
          color: rateColor(rate),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────

class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;
  const StatCard({super.key, required this.value, required this.label, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorder, width: 0.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: valueColor ?? kAmber,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: kTextMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: kTextMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ── Dark Header ───────────────────────────────────────────────────────────

class DarkHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? bottom;
  const DarkHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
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
                      subtitle,
                      style: const TextStyle(
                        color: kTextMuted,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: kTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: 12), bottom!],
        ],
      ),
    );
  }
}

// ── Setting Toggle Row ────────────────────────────────────────────────────

class SettingToggleRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SettingToggleRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      title: Text(label, style: const TextStyle(fontSize: 14, color: kTextPrimary)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(fontSize: 11, color: kTextMuted))
          : null,
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}

// ── Deadline Badge ────────────────────────────────────────────────────────

class DeadlineBadge extends StatelessWidget {
  final DateTime deadline;
  final bool isDone;
  const DeadlineBadge({super.key, required this.deadline, required this.isDone});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(deadline.year, deadline.month, deadline.day);
    final diff = due.difference(today).inDays;

    Color fg;
    String label;

    if (isDone) {
      fg = kTextMuted;
      label = formatDateShort(deadline);
    } else if (diff < 0) {
      fg = kDanger;
      label = 'atrasada ${-diff}d';
    } else if (diff == 0) {
      fg = kWarn;
      label = 'hoje';
    } else if (diff == 1) {
      fg = kWarn;
      label = 'amanhã';
    } else {
      fg = kTextMuted;
      label = formatDateShort(deadline);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule, size: 10, color: fg),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 10, color: fg)),
      ],
    );
  }
}

// ── SubTask progress bar ──────────────────────────────────────────────────

class SubTaskProgressBar extends StatelessWidget {
  final int done;
  final int total;
  const SubTaskProgressBar({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: done / total,
              backgroundColor: kSurface2,
              valueColor: const AlwaysStoppedAnimation<Color>(kTextDim),
              minHeight: 2,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text('$done/$total',
            style: const TextStyle(fontSize: 9, color: kTextMuted)),
      ],
    );
  }
}

// ── Priority indicator ────────────────────────────────────────────────────

class PriorityBar extends StatelessWidget {
  final int priority; // 0=none, 1=low, 2=med, 3=high
  const PriorityBar({super.key, required this.priority});

  Color get color {
    switch (priority) {
      case 3: return kPriorityHigh;
      case 2: return kPriorityMed;
      case 1: return kPriorityLow;
      default: return kPriorityNone;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
