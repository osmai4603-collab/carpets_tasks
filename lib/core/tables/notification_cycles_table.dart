final class NotificationCyclesTable {
  static const NotificationCyclesTable _instance =
      NotificationCyclesTable._internal();
  factory NotificationCyclesTable() => _instance;
  const NotificationCyclesTable._internal();

  final String tableName = 'notification_cycles';

  final String id = 'id';
  final String ruleKey = 'rule_key';
  final String entityType = 'entity_type';
  final String entityId = 'entity_id';
  final String notificationId = 'notification_id';
  final String openedAt = 'opened_at';
  final String closedAt = 'closed_at';
  final String androidScheduleId = 'android_schedule_id';
  final String androidScheduleStatus = 'android_schedule_status';
  final String androidDeliveryStatus = 'android_delivery_status';
  final String androidScheduledAt = 'android_scheduled_at';
  final String androidError = 'android_error';
}
