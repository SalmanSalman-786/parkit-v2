import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../models/announcement_model.dart';
import '../services/api_service.dart';

class AnnouncementTab extends StatefulWidget {
  const AnnouncementTab({super.key});

  @override
  State<AnnouncementTab> createState() => _AnnouncementTabState();
}

class _AnnouncementTabState extends State<AnnouncementTab> {
  List<AnnouncementModel> announcements = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    try {
      announcements = await ApiService.getAnnouncements();
    } catch (_) {
      announcements = [];
    }

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (announcements.isEmpty) {
      return const Center(child: Text("No announcements"));
    }

    return RefreshIndicator(
      onRefresh: loadAnnouncements,

      child: ListView.builder(
        itemCount: announcements.length,

        itemBuilder: (_, index) {
          final announcement = announcements[index];

          return Card(
            margin: const EdgeInsets.all(12),

            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.campaign)),

              title: Text(announcement.title),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const SizedBox(height: 6),

                  Text(announcement.message),

                  const SizedBox(height: 8),

                  Text(
                    timeago.format(announcement.createdAt),

                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
