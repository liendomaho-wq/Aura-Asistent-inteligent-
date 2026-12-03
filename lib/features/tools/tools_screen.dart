import 'package:flutter/material.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final List<String> _notes = [];
  final _noteController = TextEditingController();
  final _searchController = TextEditingController();
  
  final _calcController = TextEditingController();
  String _calcResult = '';

  void _addNote() {
    if (_noteController.text.isNotEmpty) {
      setState(() {
        _notes.add(_noteController.text);
        _noteController.clear();
      });
    }
  }

  void _calculate() {
    try {
      final val = double.tryParse(_calcController.text) ?? 0;
      setState(() {
        _calcResult = 'Resultado: ${val * 2}';
      });
    } catch (_) {
      setState(() => _calcResult = 'Error de cálculo');
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filteredNotes = _notes.where((n) => n.toLowerCase().contains(query)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Herramientas Aura')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Fecha y Hora:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(DateTime.now().toString()),
          const Divider(),
          const Text('Calculadora Simple', style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(
            controller: _calcController,
            decoration: const InputDecoration(labelText: 'Ingresa número para doblar'),
          ),
          ElevatedButton(onPressed: _calculate, child: const Text('Calcular')),
          Text(_calcResult),
          const Divider(),
          const Text('Notas Locales', style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(labelText: 'Buscar notas', prefixIcon: Icon(Icons.search)),
            onChanged: (_) => setState(() {}),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(labelText: 'Nueva nota'),
                ),
              ),
              IconButton(icon: const Icon(Icons.add), onPressed: _addNote),
            ],
          ),
          ...filteredNotes.map((n) => ListTile(title: Text(n))),
        ],
      ),
    );
  }
}