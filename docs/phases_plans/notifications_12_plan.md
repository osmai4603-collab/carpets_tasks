# 🔔 خطة الميزة 12: الإشعارات (Notifications)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [notifications_12_tasks.md](../phases_plans_tasks/notifications_12_tasks.md)


## الهدف
إرسال تذكيرات محلية للمستخدم بالمهام المتأخرة والمستحقات غير المسددة.

## أنواع الإشعارات
1. مهمة مسجد لم تُنجز بعد فترة محددة
2. مفرش لم يُسدد حسابه بعد إنجاز المهمة
3. ناقل لم يُسدد حسابه
4. مهمة رئيسية متوقفة في حالة معينة لفترة طويلة

## الطبقات المطلوبة
- **Entity**: `AppNotificationEntity` (id, type, title, body, relatedId, isRead, createdAt)
- **Enum**: `NotificationType` (overdueTask, unpaidWorker, unpaidTransporter, stalledMission)
- **Repository**: `NotificationRepository` (getAll, markAsRead, delete, generateNotifications)
- **Bloc**: `NotificationsBloc`
- **شاشة**: `NotificationsPage`

## التبعيات
```yaml
dependencies:
  flutter_local_notifications: ^18.x
```
