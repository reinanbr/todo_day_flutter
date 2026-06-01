import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/task_provider.dart';
import '../utils/theme.dart';
import '../widgets/common.dart';
import 'categories_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final s = provider.settings;

    return Scaffold(
      backgroundColor: kBg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          DarkHeader(
            title: 'Configurações',
            subtitle: 'PREFERÊNCIAS E DADOS',
          ),
          const SizedBox(height: 8),

          // ── Organização ───────────────────────────────────────────────
          const SectionHeader(title: 'Organização'),
          _card(
            child: _ActionRow(
              icon: Icons.label_outline,
              label: 'Categorias',
              subtitle:
                  '${provider.categories.length} categorias · criar e editar',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CategoriesScreen()),
              ),
            ),
          ),

          // ── Notificações ──────────────────────────────────────────────
          const SectionHeader(title: 'Notificações'),
          _card(
            child: Column(
              children: [
                SettingToggleRow(
                  label: 'Lembrete diário',
                  subtitle: 'Às ${s.reminderTime}',
                  value: s.dailyReminder,
                  onChanged: (v) => provider
                      .updateSettings(s.copyWith(dailyReminder: v)),
                ),
                const Divider(),
                SettingToggleRow(
                  label: 'Resumo noturno',
                  subtitle: 'Às ${s.summaryTime}',
                  value: s.nightSummary,
                  onChanged: (v) => provider
                      .updateSettings(s.copyWith(nightSummary: v)),
                ),
              ],
            ),
          ),

          // ── Aparência ─────────────────────────────────────────────────
          const SectionHeader(title: 'Aparência'),
          _card(
            child: SettingToggleRow(
              label: 'Tema escuro',
              subtitle: 'Padrão do app',
              value: s.darkMode,
              onChanged: (v) =>
                  provider.updateSettings(s.copyWith(darkMode: v)),
            ),
          ),

          // ── Dados ─────────────────────────────────────────────────────
          const SectionHeader(title: 'Dados'),
          _card(
            child: Column(
              children: [
                SettingToggleRow(
                  label: 'Backup automático',
                  subtitle: 'Salva ao fechar o app',
                  value: s.autoBackup,
                  onChanged: (v) => provider
                      .updateSettings(s.copyWith(autoBackup: v)),
                ),
                const Divider(),
                _ActionRow(
                  icon: Icons.download_outlined,
                  label: 'Exportar histórico',
                  subtitle: 'Salva tarefas e categorias em .json',
                  onTap: () => _export(context),
                ),
                const Divider(),
                _ActionRow(
                  icon: Icons.upload_outlined,
                  label: 'Importar histórico',
                  subtitle: 'Mescla com dados atuais',
                  onTap: () => _import(context),
                ),
              ],
            ),
          ),

          // ── Zona de perigo ────────────────────────────────────────────
          const SectionHeader(title: 'Zona de perigo'),
          _card(
            child: _ActionRow(
              icon: Icons.delete_forever_outlined,
              label: 'Apagar todos os dados',
              subtitle: 'Ação irreversível',
              iconColor: kDanger,
              labelColor: kDanger,
              onTap: () => _confirmClear(context),
            ),
          ),

          // ── Sobre ─────────────────────────────────────────────────────
          const SectionHeader(title: 'Sobre'),
          _card(
            child: Column(
              children: [
                const ListTile(
                  dense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                  title: Text('Versão',
                      style: TextStyle(fontSize: 13, color: kTextPrimary)),
                  trailing: Text('2.0.0',
                      style: TextStyle(fontSize: 12, color: kTextMuted)),
                ),
                const Divider(),
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 0),
                  title: const Text('Total de tarefas',
                      style: TextStyle(fontSize: 13, color: kTextPrimary)),
                  trailing: Consumer<TaskProvider>(
                    builder: (_, p, __) => Text(
                      '${p.allTasks.length}',
                      style: const TextStyle(
                          fontSize: 12, color: kTextMuted),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  static Widget _card({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kBorder, width: 0.5),
        ),
        child: child,
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final provider = context.read<TaskProvider>();
    try {
      final dir = await getTemporaryDirectory();
      final now = DateTime.now();
      final fname =
          'todo_day_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.json';
      final file = File('${dir.path}/$fname');
      await file.writeAsString(provider.exportJson());
      await Share.shareXFiles([XFile(file.path)],
          subject: 'Todo Day — Backup', text: fname);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao exportar: $e')));
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
          type: FileType.custom, allowedExtensions: ['json']);
      if (result == null || result.files.isEmpty) return;
      final path = result.files.first.path;
      if (path == null) return;
      final content = await File(path).readAsString();
      if (context.mounted) {
        final msg =
            await context.read<TaskProvider>().importJson(content);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao importar: $e')));
      }
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface,
        title: const Text('Apagar tudo?',
            style: TextStyle(color: kTextPrimary)),
        content: const Text(
          'Todas as tarefas serão removidas permanentemente. '
          'Categorias serão mantidas.',
          style: TextStyle(color: kTextSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apagar',
                style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<TaskProvider>().clearAll();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados apagados.')));
    }
  }
}

// ── Action row ────────────────────────────────────────────────────────────

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? labelColor;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? kTextMuted, size: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 14,
                          color: labelColor ?? kTextPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: kTextMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: kTextDim, size: 16),
          ],
        ),
      ),
    );
  }
}
