import 'package:flutter/material.dart';

class MasterPlanPage extends StatefulWidget {
  const MasterPlanPage({super.key});
  @override
  State<MasterPlanPage> createState() => _MasterPLanPageState();
}

class _MasterPLanPageState extends State<MasterPlanPage> {
  void _createNew() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNew,
        child: const Icon(Icons.add),
      ),
    );
  }
}
