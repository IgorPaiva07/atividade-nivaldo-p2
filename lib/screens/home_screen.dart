// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/task_provider.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          _buildQuickStats(),
          _buildSearch(),
          _buildCategoryFilter(),
          _buildTaskList(),
        ],
      ),
      floatingActionButton: _buildFab(),
    );
  }

  Widget _buildAppBar() {
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Bom dia' : now.hour < 18 ? 'Boa tarde' : 'Boa noite';
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: const Color(0xFF1A1830),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
        title: Column(mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.6), fontSize: 12)),
              Text('Minhas Tarefas', style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
            ]),
        background: Container(
          color: const Color(0xFF1A1830),
          child: Stack(children: [
            Positioned(right: -40, top: -40, child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withOpacity(0.15)),
            )),
            Positioned(right: 40, bottom: 0, child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withOpacity(0.08)),
            )),
          ]),
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (v) async {
            if (v == 'clear') await _confirmClear();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'clear', child: Row(children: [
              Icon(Icons.delete_sweep, color: Colors.red),
              SizedBox(width: 8),
              Text('Limpar concluídas'),
            ])),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    return SliverToBoxAdapter(
      child: Consumer<TaskProvider>(builder: (_, p, __) {
        final s = p.stats;
        return Container(
          color: const Color(0xFF1A1830),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Row(children: [
            _statChip('${s['total'] ?? 0}', 'total', const Color(0xFF6C63FF)),
            const SizedBox(width: 10),
            _statChip('${s['pending'] ?? 0}', 'pendentes', const Color(0xFFFFA41B)),
            const SizedBox(width: 10),
            _statChip('${s['completed'] ?? 0}', 'concluídas', const Color(0xFF4CAF50)),
            const SizedBox(width: 10),
            _statChip('${s['overdue'] ?? 0}', 'atrasadas', const Color(0xFFFF5252)),
          ]),
        );
      }),
    );
  }

  Widget _statChip(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(children: [
          Text(val, style: GoogleFonts.poppins(
            color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.poppins(
            color: color.withOpacity(0.8), fontSize: 9)),
        ]),
      ),
    );
  }

  Widget _buildSearch() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => context.read<TaskProvider>().setSearch(v),
          decoration: InputDecoration(
            hintText: 'Pesquisar tarefas...',
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF6C63FF)),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () { _searchCtrl.clear(); context.read<TaskProvider>().setSearch(''); })
                : null,
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SliverToBoxAdapter(
      child: Consumer<TaskProvider>(builder: (_, p, __) {
        return SizedBox(
          height: 42,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: TaskProvider.categories.length,
            itemBuilder: (_, i) {
              final cat = TaskProvider.categories[i];
              final sel = p.selectedCategory == cat;
              return GestureDetector(
                onTap: () => p.setCategory(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFF6C63FF) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? const Color(0xFF6C63FF) : Colors.grey.shade200),
                  ),
                  child: Text(cat, style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w500,
                    color: sel ? Colors.white : Colors.grey[600])),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildTaskList() {
    return Consumer<TaskProvider>(builder: (_, p, __) {
      if (p.isLoading) {
        return const SliverFillRemaining(child: Center(
          child: CircularProgressIndicator(color: Color(0xFF6C63FF))));
      }
      if (p.tasks.isEmpty) {
        return SliverFillRemaining(child: _emptyState());
      }
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
        sliver: SliverList(delegate: SliverChildBuilderDelegate(
          (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TaskCard(
              task: p.tasks[i],
              onToggle: () => p.toggleTask(p.tasks[i]),
              onDelete: () => p.deleteTask(p.tasks[i].id!),
              onEdit: () => _goEdit(p.tasks[i]),
            ),
          ),
          childCount: p.tasks.length,
        )),
      );
    });
  }

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AddEditTaskScreen())),
      backgroundColor: const Color(0xFF6C63FF),
      foregroundColor: Colors.white,
      elevation: 6,
      icon: const Icon(Icons.add_rounded),
      label: Text('Nova Tarefa', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
    );
  }

  Widget _emptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 90, height: 90,
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF).withOpacity(0.1),
          shape: BoxShape.circle),
        child: const Icon(Icons.task_alt_rounded, size: 44, color: Color(0xFF6C63FF)),
      ),
      const SizedBox(height: 16),
      Text('Nenhuma tarefa encontrada',
        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Text('Toque em "Nova Tarefa" para começar!',
        style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey)),
    ]));
  }

  Future<void> _goEdit(Task task) => Navigator.push(context,
    MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)));

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Limpar concluídas', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      content: Text('Deseja remover todas as tarefas concluídas?', style: GoogleFonts.poppins()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Confirmar')),
      ],
    ));
    if (ok == true && mounted) {
      await context.read<TaskProvider>().deleteCompleted();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Concluídas removidas!'), backgroundColor: Color(0xFF4CAF50)));
    }
  }
}
