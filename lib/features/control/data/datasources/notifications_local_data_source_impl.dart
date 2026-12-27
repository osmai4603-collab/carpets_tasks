import '../../../../core/database/sqlite_service.dart';
import '../../../../core/tables/notifications_table.dart';
import '../models/notification_model.dart';
import 'notifications_local_data_source.dart';

class NotificationsLocalDataSourceImpl implements NotificationsLocalDataSource {
  final SqliteService _sqliteService;

  NotificationsLocalDataSourceImpl({required SqliteService sqliteService})
      : _sqliteService = sqliteService;

  @override
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0}) async {
    final db = await _sqliteService.database;
    final table = NotificationsTable();
    final result = db.select(
      'SELECT * FROM ${table.tableName} WHERE ${table.isDeleted} = 0 ORDER BY ${table.createdAt} DESC LIMIT ? OFFSET ?',
      [limit, offset],
    );
    return result.map((json) => NotificationModel.fromJson(json)).toList();
  }

  @override
  Future<void> markNotificationAsRead(int id) async {
    final table = NotificationsTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isRead: 1,
        table.updatedAt: DateTime.now().toLocal().toIso8601String(),
      },
      where: {table.id: id},
    );
  }

  @override
  Future<void> deleteNotification(int id) async {
    final table = NotificationsTable();
    await _sqliteService.update(
      table: table.tableName,
      data: {
        table.isDeleted: 1,
        table.updatedAt: DateTime.now().toLocal().toIso8601String(),
      },
      where: {table.id: id},
    );
  }
}
