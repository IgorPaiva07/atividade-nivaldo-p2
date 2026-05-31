// lib/screens/add_edit_task_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/task_provider.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;
  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  late String _priority;
  late String _category;
  DateTime? _dueDate;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text = widget.task!.title;
      _descCtrl.text  = widget.task!.description;
      _priority       = widget.task!.priority;
      _category       = widget.task!.category;
      _dueDate        = widget.task!.dueDate;
    } else {
      _priority = 'media';
      _category = 'Geral';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1830),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_isEditing ? 'Editar Tarefa' : 'Nova Tarefa',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('Título *'),
            const SizedBox(height: 8),
            _titleField(),
            const SizedBox(height: 20),
            _label('Descrição'),
            const SizedBox(height: 8),
            _descField(),
            const SizedBox(height: 20),
            _label('Prioridade'),
            const SizedBox(height: 10),
            _prioritySelector(),
            const SizedBox(height: 20),
            _label('Categoria'),
            const SizedBox(height: 10),
            _categorySelector(),
            const SizedBox(height: 20),
            _label('Data de Vencimento'),
            const SizedBox(height: 10),
            _datePicker(),
            const SizedBox(height: 36),
            _saveButton(),
          ]),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1A1830)));

  Widget _titleField() => TextFormField(
    controller: _titleCtrl,
    style: GoogleFonts.poppins(fontSize: 14),
    maxLength: 100,
    decoration: _deco('Ex: Estudar Flutter', Icons.title_rounded),
    validator: (v) {
      if (v == null || v.trim().isEmpty) return 'Informe um título';
      if (v.trim().length < 3) return 'Mínimo 3 caracteres';
      return null;
    },
  );

  Widget _descField() => TextFormField(
    controller: _descCtrl,
    style: GoogleFonts.poppins(fontSize: 14),
    maxLines: 3, maxLength: 300,
    decoration: _deco('Detalhes adicionais...', Icons.notes_rounded),
  );

  Widget _prioritySelector() {
    const opts = [
      {'v': 'alta',  'l': 'Alta',  'c': Color(0xFFFF5252)},
      {'v': 'media', 'l': 'Média', 'c': Color(0xFFFFA41B)},
      {'v': 'baixa', 'l': 'Baixa', 'c': Color(0xFF4CAF50)},
    ];
    return Row(children: opts.map((p) {
      final sel = _priority == p['v'];
      final c = p['c'] as Color;
      return Expanded(child: GestureDetector(
        onTap: () => setState(() => _priority = p['v'] as String),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: sel ? c : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sel ? c : Colors.grey.shade300, width: sel ? 2 : 1),
          ),
          child: Center(child: Text(p['l'] as String, style: GoogleFonts.poppins(
            color: sel ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w600, fontSize: 13))),
        ),
      ));
    }).toList());
  }

  Widget _categorySelector() {
    final cats = TaskProvider.categories.skip(1).toList();
    return Wrap(spacing: 8, runSpacing: 8, children: cats.map((cat) {
      final sel = _category == cat;
      return GestureDetector(
        onTap: () => setState(() => _category = cat),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? const Color(0xFF1A1830) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? const Color(0xFF1A1830) : Colors.grey.shade300),
          ),
          child: Text(cat, style: GoogleFonts.poppins(
            color: sel ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w500, fontSize: 13)),
        ),
      );
    }).toList());
  }

  Widget _datePicker() => GestureDetector(
    onTap: () => _pickDate(),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300)),
      child: Row(children: [
        const Icon(Icons.calendar_today_rounded, color: Color(0xFF6C63FF), size: 20),
        const SizedBox(width: 12),
        Text(
          _dueDate != null ? DateFormat('dd/MM/yyyy').format(_dueDate!) : 'Selecionar data (opcional)',
          style: GoogleFonts.poppins(
            color: _dueDate != null ? const Color(0xFF1A1830) : Colors.grey, fontSize: 14)),
        const Spacer(),
        if (_dueDate != null)
          GestureDetector(
            onTap: () => setState(() => _dueDate = null),
            child: const Icon(Icons.clear, size: 18, color: Colors.grey)),
      ]),
    ),
  );

  Widget _saveButton() => SizedBox(
    width: double.infinity, height: 54,
    child: ElevatedButton(
      onPressed: _saving ? null : _save,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1A1830),
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      child: _saving
          ? const SizedBox(width: 22, height: 22,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(_isEditing ? Icons.save_rounded : Icons.add_circle_rounded),
              const SizedBox(width: 8),
              Text(_isEditing ? 'Salvar Alterações' : 'Criar Tarefa',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            ]),
    ),
  );

  InputDecoration _deco(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
    prefixIcon: Icon(icon, color: const Color(0xFF6C63FF), size: 20),
    filled: true, fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.grey.shade300)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.red)),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6C63FF))),
        child: child!),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final p = context.read<TaskProvider>();
    try {
      if (_isEditing) {
        await p.updateTask(widget.task!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          priority: _priority, category: _category, dueDate: _dueDate));
      } else {
        await p.addTask(Task(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          priority: _priority, category: _category,
          createdAt: DateTime.now(), dueDate: _dueDate));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEditing ? '✅ Tarefa atualizada!' : '✅ Tarefa criada!'),
          backgroundColor: const Color(0xFF4CAF50)));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
