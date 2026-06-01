import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/task_provider.dart';
import '../utils/theme.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final cats = provider.categories;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('Categorias'),
        actions: [
          TextButton(
            onPressed: () => _showSheet(context, null),
            child: const Text('+ Nova',
                style: TextStyle(color: kAmber, fontSize: 13)),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (ctx, i) {
          final cat = cats[i];
          final taskCount = provider.allTasks
              .where((t) => t.categoryId == cat.id)
              .length;
          final color = hexColor(cat.colorHex);
          return Container(
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorder, width: 0.5),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: color.withOpacity(0.3), width: 0.5),
                ),
                child: Center(
                  child: Text(cat.icon,
                      style: const TextStyle(fontSize: 20)),
                ),
              ),
              title: Text(cat.name,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: kTextPrimary)),
              subtitle: Text(
                '$taskCount tarefa${taskCount != 1 ? 's' : ''}',
                style: const TextStyle(fontSize: 11, color: kTextMuted),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 8),
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  GestureDetector(
                    onTap: () => _showSheet(context, cat),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.edit_outlined,
                          size: 16, color: kTextMuted),
                    ),
                  ),
                  if (cats.length > 1)
                    GestureDetector(
                      onTap: () => _confirmDelete(context, cat),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.delete_outline,
                            size: 16, color: kDanger),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSheet(BuildContext context, TaskCategory? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategorySheet(existing: existing),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, TaskCategory cat) async {
    final provider = context.read<TaskProvider>();
    final count =
        provider.allTasks.where((t) => t.categoryId == cat.id).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface,
        title: Text('Excluir "${cat.name}"?',
            style: const TextStyle(color: kTextPrimary)),
        content: Text(
          count > 0
              ? '$count tarefa(s) serão movidas para a primeira categoria.'
              : 'A categoria será removida.',
          style: const TextStyle(color: kTextSecondary),
        ),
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
    if (confirmed == true && context.mounted) {
      provider.deleteCategory(cat.id);
    }
  }
}

class _CategorySheet extends StatefulWidget {
  final TaskCategory? existing;
  const _CategorySheet({this.existing});

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late TextEditingController _nameCtrl;
  late String _color;
  late String _icon;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _color = widget.existing?.colorHex ?? kPresetColors.first;
    _icon = widget.existing?.icon ?? kPresetIcons.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final fg = hexColor(_color);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        decoration: const BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: kBorder, width: 0.5)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview + name
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: fg.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: fg.withOpacity(0.4), width: 1),
                    ),
                    child: Center(
                        child: Text(_icon,
                            style: const TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      controller: _nameCtrl,
                      autofocus: true,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: kTextPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Nome da categoria',
                        border: InputBorder.none,
                        fillColor: Colors.transparent,
                        filled: false,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Icon picker
              const Text('Ícone',
                  style: TextStyle(fontSize: 11, color: kTextMuted)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kPresetIcons.map((icon) {
                  final sel = _icon == icon;
                  return GestureDetector(
                    onTap: () => setState(() => _icon = icon),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: sel ? fg.withOpacity(0.15) : kSurface3,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: sel ? fg : kBorder, width: 0.5),
                      ),
                      child: Center(
                          child: Text(icon,
                              style: const TextStyle(fontSize: 18))),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Color picker
              const Text('Cor',
                  style: TextStyle(fontSize: 11, color: kTextMuted)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: kPresetColors.map((hex) {
                  final sel = _color == hex;
                  final color = hexColor(hex);
                  return GestureDetector(
                    onTap: () => setState(() => _color = hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(color: kTextPrimary, width: 2)
                            : null,
                      ),
                      child: sel
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 14)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: fg,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    isEdit ? 'Salvar categoria' : 'Criar categoria',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final provider = context.read<TaskProvider>();
    if (widget.existing != null) {
      provider.updateCategory(widget.existing!
          .copyWith(name: name, colorHex: _color, icon: _icon));
    } else {
      provider.addCategory(
          name: name, colorHex: _color, icon: _icon);
    }
    Navigator.pop(context);
  }
}
