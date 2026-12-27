import 'package:carpets_tasks/core/enums/notification_related_type_enum.dart';
import 'package:carpets_tasks/core/enums/notification_type_enum.dart';

final class NotificationsTable {
  static const NotificationsTable _instance = NotificationsTable._internal();
  factory NotificationsTable() => _instance;
  const NotificationsTable._internal();

  final String tableName = 'notifications';

  final String id = 'id';

  /// نوع الإشعار (type).
  /// الحالات الممكنة معرفة في [NotificationTypeEnum]:
  /// - 'overdueTask' : مهمة متأخرة
  /// - 'unpaidWorker' : مستحقات عامل
  /// - 'unpaidTransporter' : مستحقات ناقل
  /// - 'stalledMission' : مهمة متعثرة
  final String type = 'type';
  final String title = 'title';
  final String body = 'body';
  final String relatedId = 'related_id';

  /// نوع الارتباط (related_type).
  /// الحالات الممكنة معرفة في [NotificationRelatedTypeEnum]:
  /// - 'mission' : المهمة الكبرى
  /// - 'missionTask' : مهمة المسجد
  /// - 'purchase' : المشتريات
  /// - 'workerTransaction' : معاملة مالية لمفرش
  /// - 'transporterTransaction' : معاملة مالية لناقل
  final String relatedType = 'related_type';
  final String isRead = 'is_read'; // it is a number 1 or 0
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    type,
    title,
    body,
    relatedId,
    relatedType,
    isRead,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
