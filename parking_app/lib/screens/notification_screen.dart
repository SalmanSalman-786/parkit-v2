import 'package:flutter/material.dart';
import 'package:parking_app/screens/announcement_tab.dart';
import '../models/notification_model.dart';
import '../models/notification_page_response.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<NotificationModel> notifications = [];

  final ScrollController _scrollController = ScrollController();

  bool loadingMore = false;

  bool loading = true;

  int currentPage = 0;

  bool hasNext = true;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    loadNotifications();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          hasNext &&
          !loadingMore) {
        loadMoreNotifications();
      }
    });
  }

  Future<void> loadNotifications() async {
    final NotificationPageResponse page = await ApiService.getNotifications(
      page: 0,
      size: 20,
    );

    if (!mounted) return;

    setState(() {
      notifications = page.notifications;
      currentPage = page.currentPage;
      hasNext = page.hasNext;
      loading = false;
    });
  }

  Future<void> loadMoreNotifications() async {
    if (!hasNext || loadingMore) return;

    setState(() {
      loadingMore = true;
    });

    final page = await ApiService.getNotifications(
      page: currentPage + 1,
      size: 20,
    );

    if (!mounted) return;

    setState(() {
      notifications.addAll(page.notifications);
      currentPage = page.currentPage;
      hasNext = page.hasNext;
      loadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        toolbarHeight: 85,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFF0F172A),
        centerTitle: false,

        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Notifications",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                "Bookings, reminders and ParkIt updates",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        actions: [
          IconButton(
            tooltip: "Mark all as read",
            onPressed: () async {
              await ApiService.markAllNotificationsRead();

              HapticFeedback.lightImpact();

              loadNotifications();
            },
            icon: const Icon(Icons.done_all),
          ),

          IconButton(
            tooltip: "Clear read",
            onPressed: () async {
              await ApiService.clearReadNotifications();

              HapticFeedback.lightImpact();

              loadNotifications();
            },
            icon: const Icon(Icons.delete_sweep),
          ),

          const SizedBox(width: 8),
        ],

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(14),
              ),

              child: TabBar(
                controller: _tabController,

                dividerColor: Colors.transparent,

                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                  ),
                ),

                indicatorSize: TabBarIndicatorSize.tab,

                labelColor: Colors.white,

                unselectedLabelColor: Colors.grey,

                tabs: const [
                  Tab(text: "Alerts"),

                  Tab(text: "Announcements"),
                ],
              ),
            ),
          ),
        ),
      ),

      body: TabBarView(
        controller: _tabController,

        children: [
          buildAlerts(),

          Container(
            color: const Color(0xFF0F172A),

            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.campaign_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),

                      const SizedBox(width: 16),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "ParkIt Announcements",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            SizedBox(height: 4),

                            Text(
                              "Latest offers, maintenance notices and important updates.",
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: const AnnouncementTab(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: notifications.any((n) => !n.isRead)
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              onPressed: () async {
                await ApiService.markAllNotificationsRead();

                HapticFeedback.lightImpact();

                loadNotifications();
              },
              icon: const Icon(Icons.done_all),
              label: const Text("Mark all read"),
            )
          : null,
    );
  }

  Widget buildAlerts() {
    if (loading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, index) {
          return Container(
            height: 105,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
          );
        },
      );
    }

    if (notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .8, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1E3A8A).withOpacity(.15),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF60A5FA),
                    size: 56,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                "You're all caught up",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                "Booking confirmations, reminders,\npayments and updates from ParkIt\nwill appear here.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: loadNotifications,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text("Refresh"),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2563EB),
      backgroundColor: const Color(0xFF1E293B),
      strokeWidth: 3,
      onRefresh: loadNotifications,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: notifications.length + (loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= notifications.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final notification = notifications[index];

          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 250 + (index * 70)),
            tween: Tween(begin: 0, end: 1),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 25 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Dismissible(
              key: ValueKey(notification.id),
              direction: DismissDirection.endToStart,

              background: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete_outline, color: Colors.white, size: 30),
                    SizedBox(height: 6),
                    Text(
                      "Delete",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              confirmDismiss: (_) async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                              size: 36,
                            ),
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            "Delete Notification?",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            "This notification will be permanently removed from your account.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 28),

                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white70,
                                    side: const BorderSide(
                                      color: Colors.white24,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text("Cancel"),
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text("Delete"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                if (result == true) {
                  await ApiService.deleteNotification(notification.id);

                  HapticFeedback.lightImpact();

                  setState(() {
                    notifications.removeAt(index);
                  });

                  return true;
                }

                return false;
              },

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: notification.isRead
                      ? const Color(0xFF1E293B)
                      : const Color(0xFF1B263B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: notification.isRead
                        ? Colors.white10
                        : const Color(0xFF3B82F6).withOpacity(.35),
                  ),
                  boxShadow: [
                    if (!notification.isRead)
                      BoxShadow(
                        color: const Color(0xFF2563EB).withOpacity(.18),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () async {
                    if (!notification.isRead) {
                      await ApiService.markNotificationRead(notification.id);

                      HapticFeedback.lightImpact();

                      loadNotifications();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildNotificationIcon(notification),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      notification.title,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: notification.isRead
                                            ? FontWeight.w600
                                            : FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (!notification.isRead)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2563EB),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        "NEW",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Text(
                                notification.message,
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 14,
                                  height: 1.45,
                                ),
                              ),

                              const SizedBox(height: 14),

                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 14,
                                    color: Colors.grey.shade500,
                                  ),

                                  const SizedBox(width: 5),

                                  Text(
                                    timeago.format(notification.createdAt),
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildNotificationIcon(NotificationModel notification) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            getNotificationColor(notification.type).withOpacity(.9),
            getNotificationColor(notification.type),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: getNotificationColor(notification.type).withOpacity(.30),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        getNotificationIcon(notification.type),
        color: Colors.white,
        size: 26,
      ),
    );
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case "BOOKING_CONFIRMED":
        return Icons.check_circle;

      case "BOOKING_REMINDER":
        return Icons.alarm;

      case "BOOKING_WARNING":
        return Icons.warning_amber;

      case "BOOKING_STARTED":
        return Icons.play_circle_fill;

      case "PARKING_EXPIRY":
        return Icons.schedule;

      case "PARKING_TIME_OVER":
        return Icons.timer_off;

      case "FINE_UPDATED":
        return Icons.gavel;

      case "FINE_PAID":
        return Icons.payments;

      case "BOOKING_CANCELLED":
        return Icons.cancel;

      case "AUTO_CANCELLED":
        return Icons.block;

      case "REFUND_PROCESSED":
        return Icons.currency_rupee;

      case "ENTRY_SUCCESS":
        return Icons.login;

      case "EXIT_SUCCESS":
        return Icons.logout;

      case "ANNOUNCEMENT":
        return Icons.campaign;

      default:
        return Icons.notifications;
    }
  }

  Color getNotificationColor(String type) {
    switch (type) {
      case "BOOKING_CONFIRMED":
        return Colors.green;

      case "BOOKING_REMINDER":
        return Colors.orange;

      case "BOOKING_WARNING":
        return Colors.deepOrange;

      case "BOOKING_STARTED":
        return Colors.blue;

      case "PARKING_EXPIRY":
        return Colors.purple;

      case "PARKING_TIME_OVER":
        return Colors.red;

      case "FINE_UPDATED":
        return Colors.redAccent;

      case "FINE_PAID":
        return Colors.green;

      case "BOOKING_CANCELLED":
        return Colors.red;

      case "AUTO_CANCELLED":
        return Colors.red.shade900;

      case "REFUND_PROCESSED":
        return Colors.teal;

      case "ENTRY_SUCCESS":
        return Colors.green;

      case "EXIT_SUCCESS":
        return Colors.indigo;

      case "ANNOUNCEMENT":
        return Colors.deepPurple;

      default:
        return Colors.grey;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
