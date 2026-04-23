//target_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../logic/target/target_bloc.dart';
import '../../../../logic/target/target_event.dart';
import '../../../../logic/target/target_state.dart';
import '../target/widget/targert_card.dart';
import '../../../../data/repositories/target/target_repository.dart';
import '../../../widgets/add_item_dialog.dart';
import '../../../../data/models/target/target_model.dart';

class TargetPage extends StatelessWidget {
  const TargetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TargetBloc(TargetRepository())..add(LoadTargetsEvent()),
      child: Scaffold(
        floatingActionButton: Builder(
          builder: (innerContext) {
            return FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () => _showAddTargetDialog(innerContext),
            );
          },
        ),

        appBar: AppBar(title: const Text("My Targets")),
        body: BlocBuilder<TargetBloc, TargetState>(
          builder: (context, state) {
            if (state is TargetLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is TargetLoaded) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.targets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return TargetCard(
                    model: state.targets[index],
                    onDelete: () {
                      context.read<TargetBloc>().add(
                        DeleteTargetEvent(state.targets[index].id),
                      );
                    },
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  void _showAddTargetDialog(BuildContext context) async {
    final result = await showAddItemDialog(
      context: context,
      title: "Add Target",
      fields: ["Title"],
      onSubmit: (_) async {},
    );

    print("DEBUG: Dialog returned = $result");

    if (result == null) {
      print("DEBUG: Dialog returned null");
      return;
    }

    final title = result["Title"]!.trim();
    print("UI: Title collected = $title");

    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    print("DEBUG: picked date = $picked");

    if (picked == null) return;

    final newTarget = TargetModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      endDate: picked,
    );

    print("UI: Sending AddTargetEvent(title=$title)");

    context.read<TargetBloc>().add(AddTargetEvent(newTarget));
  }
}
