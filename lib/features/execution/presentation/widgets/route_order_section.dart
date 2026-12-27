import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class RouteOrderSection extends StatelessWidget {
  final List<MissionTaskEntity> tasks;
  final Widget Function(BuildContext context, MissionTaskEntity task)
  itemBuilder;
  final ValueChanged<List<int>> onReorder;

  const RouteOrderSection({
    super.key,
    required this.tasks,
    required this.itemBuilder,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  localization.routePlanningTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Icon(
                Icons.drag_handle,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(localization.dragToReorder),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: tasks.length,
            onReorderItem: (oldIndex, newIndex) {
              final reorderedTasks = List<MissionTaskEntity>.of(tasks);
              final task = reorderedTasks.removeAt(oldIndex);
              reorderedTasks.insert(newIndex, task);
              onReorder(reorderedTasks.map((task) => task.id).toList());
            },
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Padding(
                key: ValueKey(task.id),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                        Text('${index + 1}'),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: itemBuilder(context, task)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
