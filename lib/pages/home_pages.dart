import 'package:flutter/material.dart';
import '../models/task.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Task> _tasks = [];

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _pickedDate;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickDate(BuildContext ctx, {DateTime? initial}) async {
    final now = DateTime.now();
    final res = await showDatePicker(
      context: ctx,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (res != null) setState(() => _pickedDate = res);
  }

  void _openAddDialog() {
    _titleCtrl.clear();
    _descCtrl.clear();
    _pickedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSB) => AlertDialog(
          title: const Text('Nueva tarea'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _pickedDate == null
                            ? 'Sin fecha'
                            : 'Fecha: ${_fmt(_pickedDate!)}',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await _pickDate(ctx, initial: _pickedDate);
                        setSB(() {});
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Elegir'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final title = _titleCtrl.text.trim();
                final desc = _descCtrl.text.trim();
                if (title.isEmpty) return;
                setState(() {
                  _tasks.add(
                    Task(
                      title,
                      description: desc,
                      date: _pickedDate ?? DateTime.now(),
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleTask(int index, bool? v) {
    setState(() => _tasks[index].done = v ?? false);
  }

  void _showDetails(Task t) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, size: 18),
                const SizedBox(width: 6),
                Text(_fmt(t.date)),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.description.isEmpty ? 'Sin descripción.' : t.description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Seguro que quieres eliminar "${_tasks[index].title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _tasks.removeAt(index));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tarea eliminada')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => !t.done).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Mis Tareas ($pending pendientes)'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const Divider(height: 0),
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('No hay tareas agregadas aun'))
                : ListView.separated(
                    itemCount: _tasks.length,
                    separatorBuilder: (context, _) => const Divider(height: 0),
                    itemBuilder: (context, index) {
                      final t = _tasks[index];
                      return ListTile(
                        leading: Checkbox(
                          value: t.done,
                          onChanged: (v) => _toggleTask(index, v),
                        ),
                        title: Text(
                          t.title,
                          style: TextStyle(
                            decoration: t.done
                                ? TextDecoration.lineThrough
                                : null,
                            color: t.done
                                ? const Color.fromARGB(137, 8, 25, 154)
                                : null,
                          ),
                        ),
                        subtitle: Text('Fecha: ${_fmt(t.date)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Detalles',
                              icon: const Icon(Icons.info_outline),
                              onPressed: () => _showDetails(t),
                            ),
                            IconButton(
                              tooltip: 'Eliminar',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _confirmDelete(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }
}
