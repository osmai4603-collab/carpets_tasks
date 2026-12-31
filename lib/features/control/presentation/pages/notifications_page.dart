import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/enums/notification_type_enum.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_entity.dart';
import '../cubit/notifications_cubit.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationsCubit>(
      create: (context) => sl<NotificationsCubit>()..loadNotifications(),
      child: const NotificationsView(),
    );
  }
}

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.notificationsTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(AppIcons.sync, color: colors.primary),
            onPressed: () =>
                context.read<NotificationsCubit>().loadNotifications(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(localization, colors),
          Expanded(
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state is NotificationsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is NotificationsError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.info,
                          size: AppSizes.iconHuge,
                          color: colors.error,
                        ),
                        Spacing.verticalSpaceMedium,
                        Text(
                          state.message,
                          style: TextStyle(color: colors.error),
                        ),
                        Spacing.verticalSpaceMedium,
                        ElevatedButton(
                          onPressed: () => context
                              .read<NotificationsCubit>()
                              .loadNotifications(),
                          child: Text(localization.checkNotifications),
                        ),
                      ],
                    ),
                  );
                } else if (state is NotificationsLoaded) {
                  final filtered = _filterNotifications(state.notifications);
                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(
                        localization.notificationsEmpty,
                        style: TextStyle(
                          color: colors.onSurface.withAlpha(127),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: Spacing.mediumPadding,
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final notification = filtered[index];
                      return _buildNotificationItem(
                        context,
                        notification,
                        localization,
                        colors,
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final categories = [
      {'id': 'all', 'label': localization.notificationsCategoryAll},
      {
        'id': 'operations',
        'label': localization.notificationsCategoryOperations,
      },
      {'id': 'finance', 'label': localization.notificationsCategoryFinance},
    ];

    return Container(
      padding: Spacing.smallPaddingVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat['id'];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ChoiceChip(
              label: Text(
                cat['label']!,
                style: TextStyle(
                  color: isSelected ? Colors.white : colors.onSurface,
                ),
              ),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _selectedCategory = cat['id']!;
                  });
                }
              },
              selectedColor: colors.primary,
            ),
          );
        }).toList(),
      ),
    );
  }

  List<NotificationEntity> _filterNotifications(List<NotificationEntity> list) {
    if (_selectedCategory == 'all') return list;
    if (_selectedCategory == 'operations') {
      return list
          .where(
            (n) =>
                n.type == 'overdue_task' ||
                n.type == 'overdue_campaign' ||
                n.type == 'stalled_mission',
          )
          .toList();
    }
    if (_selectedCategory == 'finance') {
      return list
          .where(
            (n) => n.type == 'unpaid_worker' || n.type == 'unpaid_transporter',
          )
          .toList();
    }
    return list;
  }

  Widget _buildNotificationItem(
    BuildContext context,
    NotificationEntity notification,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final typeEnum = _getTypeEnum(notification.type);
    final displayTypeName =
        typeEnum?.displayName(localization) ?? notification.type;
    final isUnread = !notification.isRead;

    Color itemColor;
    IconData icon;
    if (notification.type == 'overdue_task' ||
        notification.type == 'overdue_campaign') {
      itemColor = colors.error;
      icon = AppIcons.tasks;
    } else if (notification.type == 'stalled_mission') {
      itemColor = colors.secondary;
      icon = AppIcons.missions;
    } else {
      itemColor = colors.tertiary;
      icon = AppIcons.payment;
    }

    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20.0),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: AppRadius.mediumBorderRadius,
        ),
        child: const Icon(AppIcons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        context.read<NotificationsCubit>().deleteNotification(notification.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: Spacing.medium),
        decoration: BoxDecoration(
          color: isUnread ? itemColor.withAlpha(20) : colors.surface,
          borderRadius: AppRadius.mediumBorderRadius,
          border: Border.all(
            color: isUnread
                ? itemColor.withAlpha(127)
                : colors.outlineVariant.withAlpha(127),
            width: isUnread ? 1.5 : 1.0,
          ),
        ),
        child: ListTile(
          onTap: () {
            if (isUnread) {
              context.read<NotificationsCubit>().markAsRead(notification.id);
            }
          },
          leading: Container(
            padding: Spacing.smallPadding,
            decoration: BoxDecoration(
              color: itemColor.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: itemColor, size: AppSizes.iconMedium),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                    color: colors.onSurface,
                  ),
                ),
              ),
              if (isUnread)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: AppRadius.smallBorderRadius,
                  ),
                  child: Text(
                    localization.newLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Spacing.verticalSpaceTiny,
              Text(
                notification.body,
                style: TextStyle(
                  color: colors.onSurface.withAlpha(178),
                  fontSize: 12,
                ),
              ),
              Spacing.verticalSpaceTiny,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    displayTypeName,
                    style: TextStyle(
                      color: itemColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    notification.createdAt,
                    style: TextStyle(
                      color: colors.onSurface.withAlpha(102),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(AppIcons.delete, color: colors.error.withAlpha(153)),
            onPressed: () {
              context.read<NotificationsCubit>().deleteNotification(
                notification.id,
              );
            },
          ),
        ),
      ),
    );
  }

  NotificationTypeEnum? _getTypeEnum(String type) {
    try {
      return NotificationTypeEnum.of(type);
    } catch (_) {
      return null;
    }
  }
}
