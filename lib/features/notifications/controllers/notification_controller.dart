import 'package:get/get.dart';
import '../../../data/models/notification_model.dart';


enum NotificationFilter { all, unread, important }

class NotificationController extends GetxController {
  var notifications = <NotificationModel>[].obs;
  var isLoading = true.obs;
  var searchQuery = ''.obs;

  var selectedFilter = NotificationFilter.all.obs;

  List<NotificationModel> get filteredNotifications {
   List<NotificationModel> baseFilteredList;
    switch (selectedFilter.value) {
      case NotificationFilter.unread:
        baseFilteredList = notifications.where((n) => !n.isRead).toList();
        break;
      case NotificationFilter.important:
        baseFilteredList = notifications.where((n) => n.isImportant).toList();
        break;
      case NotificationFilter.all:
      default:baseFilteredList = notifications.toList();
    }

    if (searchQuery.value.trim().isEmpty) {
      return baseFilteredList;
    } else {
      final query = searchQuery.value.trim().toLowerCase();
      return baseFilteredList.where((notification) {
        final titleMatch = notification.title.toLowerCase().contains(query);
        final bodyMatch = notification.body.toLowerCase().contains(query);
        return titleMatch || bodyMatch;
      }).toList();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }
  void toggleImportantStatus(int id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifications[index].isImportant = !notifications[index].isImportant;
      notifications.refresh();
    }
  }
  void fetchNotifications() async {
    await Future.delayed(const Duration(seconds: 1));
    var dummyNotifications = [
      NotificationModel(id: 1, title: "تم تحديث ملفك الشخصي", body: "تم تغيير صورة العرض بنجاح. النظام الآن يعكس التغييرات الجديدة في جميع الأقسام.", timestamp: DateTime.now().subtract(const Duration(minutes: 5)), type: NotificationType.success),
      NotificationModel(id: 2, title: "تذكير بالموعد الهام", body: "لديك اجتماع مع فريق التصميم اليوم الساعة 3:00 مساءً لمناقشة الخطط الربع سنوية واستعراض النتائج الأولية للمشروع الجديد الذي تم إطلاقه الأسبوع الماضي.", timestamp: DateTime.now().subtract(const Duration(hours: 2)), isImportant: true), // <<-- مهم
      NotificationModel(id: 3, title: "تحذير أمني", body: "تم تسجيل دخول من جهاز جديد. هل هذا أنت؟", timestamp: DateTime.now().subtract(const Duration(days: 1)), type: NotificationType.warning, isRead: true),
      NotificationModel(id: 4, title: "عرض جديد!", body: "خصم 20% على جميع المنتجات لفترة محدودة.", timestamp: DateTime.now().subtract(const Duration(days: 3)), isRead: true, isImportant: true), // <<-- مهم
    ];
    notifications.assignAll(dummyNotifications);
    isLoading.value = false;
  }
  void changeFilter(NotificationFilter filter) {
    selectedFilter.value = filter;
  }
  void markAsRead(int id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index].isRead = true;
      notifications.refresh();
    }
  }

  void deleteNotification(int id) {
    notifications.removeWhere((n) => n.id == id);
  }

  void markAllAsRead() {
    for (var notification in notifications) {
      notification.isRead = true;
    }
    notifications.refresh();
  }
}