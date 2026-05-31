// lib/widgets/task_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  Color get _priorityColor {
    switch (task.priority) {
      case 'alta':  return const Color(0xFFFF5252);
      case 'baixa': return const Color(0xFF4CAF50);
      default:      return const Color(0xFFFFA41B);
    }
  }

  bool get _isOverdue =>
      task.dueDate != null &&
      task.dueDate!.isBefore(DateTime.now()) &&
      !task.isCompleted;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Editar',
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14)),
          ),
          SlidableAction(
            onPressed: (_) => _confirmDelete(context),
            backgroundColor: const Color(0xFFFF5252),
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Excluir',
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(14),
              bottomRight: Radius.circular(14)),
          ),
        ],
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: task.isCompleted ? 0.65 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border(left: BorderSide(color: _priorityColor, width: 4)),
            boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _checkbox(),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(task.title, style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1830),
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: Colors.grey))),
                  _priorityBadge(),
                ]),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(task.description, style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.grey[600],
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 8),
                Row(children: [
                  _pill(task.category, Icons.folder_outlined, const Color(0xFF6C63FF)),
                  if (task.dueDate != null) ...[
                    const SizedBox(width: 6),
                    _pill(
                      DateFormat('dd/MM/yy').format(task.dueDate!),
                      Icons.calendar_today_rounded,
                      _isOverdue ? const Color(0xFFFF5252) : Colors.grey[500]!,
                      overdue: _isOverdue),
                  ],
                ]),
              ])),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _checkbox() {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24, height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: task.isCompleted ? _priorityColor : Colors.white,
          border: Border.all(
            color: task.isCompleted ? _priorityColor : Colors.grey.shade300,
            width: 2)),
        child: task.isCompleted
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _priorityBadge() {
    final labels = {'alta': 'ALTA', 'media': 'MÉDIA', 'baixa': 'BAIXA'};
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _priorityColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20)),
      child: Text(labels[task.priority] ?? 'MÉDIA', style: GoogleFonts.poppins(
        fontSize: 9, fontWeight: FontWeight.bold, color: _priorityColor)),
    );
  }

  Widget _pill(String label, IconData icon, Color color, {bool overdue = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(overdue ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: color),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(
          fontSize: 10, fontWeight: FontWeight.w500, color: color)),
      ]),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Excluir tarefa?', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Esta ação não pode ser desfeita.', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) onDelete();
  }
}
