import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../data/models/notification_model.dart';
import '../controllers/notification_controller.dart';

const Color backgroundColor = Color(0xFFF9F9F9);
const Color primaryTextColor = Color(0xFF333333);
const Color secondaryTextColor = Color(0xFF666666);
const Color accentColor = Color(0xFFFFAB91);
const Color iconBackgroundColor = Color(0xFFE0F2F1);

class NotificationView extends GetView<NotificationController> {
  const NotificationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    timeago.setLocaleMessages('ar', timeago.ArMessages());

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('الإشعارات',
            style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold, color: primaryTextColor)),
        centerTitle: true,
        backgroundColor: backgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildElegantToggleBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(color: accentColor));
              }
              final notifications = controller.filteredNotifications;
              if (notifications.isEmpty) {
                return _buildFilteredEmptyState(
                    controller.selectedFilter.value);
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  return NotificationCard(notification: notifications[index])
                      .animate()
                      .fade(duration: 500.ms, delay: (100 * index).ms)
                      .slideY(
                      begin: 0.3, duration: 500.ms, curve: Curves.easeOut);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildElegantToggleBar() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Obx(() =>
          Row(
            children: [
              _buildToggleItem(
                'الكل',
                NotificationFilter.all,
                controller.selectedFilter.value,
              ),
              _buildToggleItem(
                'جديد',
                NotificationFilter.unread,
                controller.selectedFilter.value,
              ),
              _buildToggleItem(
                'مهم',
                NotificationFilter.important,
                controller.selectedFilter.value,
              ),
            ],
          )),
    );
  }

  Widget _buildToggleItem(String title, NotificationFilter filter,
      NotificationFilter currentFilter) {
    final bool isSelected = filter == currentFilter;

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeFilter(filter),
        child: AnimatedContainer(
          duration: 300.ms,
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
              BoxShadow(
                color: accentColor.withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              )
            ]
                : [],
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: 300.ms,
              style: GoogleFonts.cairo(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? Colors.white
                    : primaryTextColor.withOpacity(0.7),
              ),
              child: Text(title),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilteredEmptyState(NotificationFilter filter) {
    String message;
    IconData icon;
    switch (filter) {
      case NotificationFilter.unread:
        message = 'لا توجد إشعارات جديدة!';
        icon = Icons.done_all;
        break;
      case NotificationFilter.important:
        message = 'ليس لديك إشعارات مهمة';
        icon = Icons.star_border;
        break;
      default:
        message = 'لا توجد إشعارات لعرضها';
        icon = Icons.notifications_paused_outlined;
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(message,
              style: GoogleFonts.cairo(fontSize: 18, color: Colors.grey[600])),
        ],
      ).animate().fadeIn(),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: TextField(
        onChanged: (value) => controller.updateSearchQuery(value),
        style: GoogleFonts.cairo(color: primaryTextColor),
        decoration: InputDecoration(
          hintText: 'ابحث في الإشعارات...',
          hintStyle: GoogleFonts.cairo(color: Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: Colors.grey.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
              vertical: 0, horizontal: 16),
        ),
      ),
    );
  }

}
class NotificationCard extends StatefulWidget {
  final NotificationModel notification;

  const NotificationCard({Key? key, required this.notification})
      : super(key: key);

  @override
  _NotificationCardState createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  bool _isExpanded = false;
  final controller = Get.find<NotificationController>();

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(widget.notification.id),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
          if (_isExpanded && !widget.notification.isRead) {
            controller.markAsRead(widget.notification.id);
          }
        },
        child: AnimatedContainer(
          duration: 300.ms,
          curve: Curves.fastOutSlowIn,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: !widget.notification.isRead
                  ? accentColor.withOpacity(0.5)
                  : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.notification.title,
                            style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: primaryTextColor)),
                        const SizedBox(height: 4),
                        AnimatedSize(
                          duration: 300.ms,
                          curve: Curves.fastOutSlowIn,
                          child: Text(
                            widget.notification.body,
                            maxLines: _isExpanded ? null : 2,
                            overflow:
                                _isExpanded ? null : TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                                fontSize: 14,
                                color: secondaryTextColor,
                                height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      widget.notification.isImportant
                          ? Icons.star
                          : Icons.star_border,
                      color: widget.notification.isImportant
                          ? Colors.amber[600]
                          : Colors.grey,
                    ),
                    onPressed: () {
                      controller.toggleImportantStatus(widget.notification.id);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    timeago.format(widget.notification.timestamp, locale: 'ar'),
                    style: GoogleFonts.cairo(
                        fontSize: 12, color: Colors.grey[500]),
                  ),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0, // 0.5 = 180 درجة
                    duration: 300.ms,
                    child: const Icon(Icons.expand_more, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
