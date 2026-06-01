import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task? task;
  const TaskDetailScreen({super.key, this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late String _categoryId;
  DateTime? _deadline;
  late List<SubTask> _subTasks;
  late int _priority;
  final _newSubCtrl = TextEditingController();
  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _deadline = t?.deadline;
    _subTasks = t != null ? List.from(t.subTasks) : [];
    _priority = t?.priority ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TaskProvider>();
      setState(() {
        _categoryId = t?.categoryId ??
            (provider.categories.isNotEmpty
                ? provider.categories.first.id
                : 'personal');
      });
    });
    _categoryId = t?.categoryId ?? 'personal';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _newSubCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final categories = provider.categories;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kSurface,
        title: Text(_isEdit ? 'Editar tarefa' : 'Nova tarefa'),
        actions: [
          if (_isEdit)
            TextButton(
              onPressed: _confirmDelete,
              child: const Text('Excluir',
                  style: TextStyle(color: kDanger, fontSize: 13)),
            ),
          TextButton(
            onPressed: _save,
            child: const Text('Salvar',
                style: TextStyle(
                    color: kAmber,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Title ─────────────────────────────────────────────────────
          _section(
            child: TextField(
              controller: _titleCtrl,
              autofocus: !_isEdit,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: kTextPrimary),
              decoration: const InputDecoration(
                hintText: 'Título da tarefa',
                border: InputBorder.none,
                fillColor: Colors.transparent,
                filled: false,
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
            ),
          ),
          const SizedBox(height: 10),

          // ── Description ───────────────────────────────────────────────
          _section(
            child: TextField(
              controller: _descCtrl,
              style: const TextStyle(fontSize: 13, color: kTextSecondary),
              decoration: const InputDecoration(
                hintText: 'Adicionar descrição...',
                border: InputBorder.none,
                fillColor: Colors.transparent,
                filled: false,
                prefixIcon: Icon(Icons.notes_outlined,
                    color: kTextMuted, size: 18),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
              minLines: 2,
            ),
          ),
          const SizedBox(height: 10),

          // ── Priority ──────────────────────────────────────────────────
          _section(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Prioridade',
                    style: TextStyle(fontSize: 11, color: kTextMuted)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _priorityBtn(0, 'Nenhuma', kTextDim),
                    const SizedBox(width: 8),
                    _priorityBtn(1, 'Baixa', kPriorityLow),
                    const SizedBox(width: 8),
                    _priorityBtn(2, 'Média', kPriorityMed),
                    const SizedBox(width: 8),
                    _priorityBtn(3, 'Alta', kPriorityHigh),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Category ──────────────────────────────────────────────────
          _section(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Categoria',
                    style: TextStyle(fontSize: 11, color: kTextMuted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((cat) {
                    final selected = _categoryId == cat.id;
                    final fg = hexColor(cat.colorHex);
                    return GestureDetector(
                      onTap: () => setState(() => _categoryId = cat.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected
                              ? fg.withOpacity(0.15)
                              : kSurface3,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: selected ? fg : kBorder,
                            width: selected ? 1 : 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(cat.icon,
                                style: const TextStyle(fontSize: 13)),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                color:
                                    selected ? fg : kTextSecondary,
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Deadline ──────────────────────────────────────────────────
          _section(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: Icon(
                Icons.event_outlined,
                color: _deadline != null ? kAmber : kTextMuted,
                size: 18,
              ),
              title: Text(
                _deadline != null
                    ? formatDate(_deadline!)
                    : 'Adicionar prazo',
                style: TextStyle(
                  fontSize: 14,
                  color: _deadline != null ? kAmber : kTextMuted,
                ),
              ),
              trailing: _deadline != null
                  ? GestureDetector(
                      onTap: () => setState(() => _deadline = null),
                      child: const Icon(Icons.close,
                          size: 16, color: kTextMuted),
                    )
                  : const Icon(Icons.chevron_right,
                      size: 16, color: kTextMuted),
              onTap: _pickDeadline,
            ),
          ),
          const SizedBox(height: 10),

          // ── Subtasks ──────────────────────────────────────────────────
          _section(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Subtarefas',
                        style: TextStyle(fontSize: 11, color: kTextMuted)),
                    const Spacer(),
                    if (_subTasks.isNotEmpty) ...[
                      Text(
                        '${_subTasks.where((s) => s.isDone).length}/${_subTasks.length}',
                        style: const TextStyle(
                            fontSize: 11, color: kTextMuted),
                      ),
                    ],
                  ],
                ),
                if (_subTasks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SubTaskProgressBar(
                    done: _subTasks.where((s) => s.isDone).length,
                    total: _subTasks.length,
                  ),
                ],
                const SizedBox(height: 10),
                // Sub-task list
                ..._subTasks.asMap().entries.map((entry) {
                  final sub = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: kSurface2, width: 0.5)),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() {
                            final idx = _subTasks
                                .indexWhere((s) => s.id == sub.id);
                            if (idx != -1) {
                              _subTasks[idx] =
                                  sub.copyWith(isDone: !sub.isDone);
                            }
                          }),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: sub.isDone
                                    ? kAmber
                                    : Colors.transparent,
                                border: Border.all(
                                  color:
                                      sub.isDone ? kAmber : kBorder2,
                                  width: 1.5,
                                ),
                              ),
                              child: sub.isDone
                                  ? const Icon(Icons.check,
                                      color: kSurface, size: 10)
                                  : null,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            sub.title,
                            style: TextStyle(
                              fontSize: 13,
                              color: sub.isDone
                                  ? kTextMuted
                                  : kTextSecondary,
                              decoration: sub.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: kTextMuted,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() {
                            _subTasks.removeWhere((s) => s.id == sub.id);
                          }),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 4),
                            child: Icon(Icons.close,
                                size: 14, color: kTextDim),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                // Add sub-task input
                Row(
                  children: [
                    const Icon(Icons.add, color: kAmber, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _newSubCtrl,
                        style: const TextStyle(
                            fontSize: 13, color: kTextSecondary),
                        decoration: const InputDecoration(
                          hintText: 'Adicionar subtarefa...',
                          hintStyle:
                              TextStyle(color: kTextMuted, fontSize: 13),
                          border: InputBorder.none,
                          fillColor: Colors.transparent,
                          filled: false,
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 8),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: _addSubTask,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _addSubTask(_newSubCtrl.text),
                      child: const Text('Adicionar',
                          style:
                              TextStyle(color: kAmber, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Save ──────────────────────────────────────────────────────
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              _isEdit ? 'Salvar alterações' : 'Criar tarefa',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _section({required Widget child, EdgeInsets? padding}) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder, width: 0.5),
      ),
      child: padding != null ? Padding(padding: padding, child: child) : child,
    );
  }

  Widget _priorityBtn(int value, String label, Color color) {
    final selected = _priority == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.15) : kSurface3,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: selected ? color : kBorder,
              width: selected ? 1 : 0.5,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle),
              ),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: selected ? color : kTextMuted)),
            ],
          ),
        ),
      ),
    );
  }

  void _addSubTask(String val) {
    final title = val.trim();
    if (title.isEmpty) return;
    setState(() {
      _subTasks.add(SubTask(id: const Uuid().v4(), title: title));
    });
    _newSubCtrl.clear();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: kAmber),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O título é obrigatório')),
      );
      return;
    }
    final provider = context.read<TaskProvider>();
    if (_isEdit) {
      provider.updateTask(widget.task!.copyWith(
        title: title,
        description: _descCtrl.text.trim(),
        categoryId: _categoryId,
        deadline: _deadline,
        clearDeadline: _deadline == null,
        subTasks: _subTasks,
        priority: _priority,
      ));
    } else {
      provider.addTask(
        title: title,
        categoryId: _categoryId,
        description: _descCtrl.text.trim(),
        deadline: _deadline,
        subTasks: _subTasks,
        priority: _priority,
      );
    }
    Navigator.pop(context);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface,
        title: const Text('Excluir tarefa?',
            style: TextStyle(color: kTextPrimary)),
        content: const Text('Esta ação não pode ser desfeita.',
            style: TextStyle(color: kTextSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir',
                style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<TaskProvider>().deleteTask(widget.task!.id);
      Navigator.pop(context);
    }
  }
}
