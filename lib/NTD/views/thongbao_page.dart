// lib/NTD/views/thongbao_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_an_mobile/UngVien/services/notification_service.dart';
import '../services/invitation_service.dart';

class ThongBaoPage extends StatefulWidget {
  const ThongBaoPage({super.key});

  @override
  State<ThongBaoPage> createState() => _ThongBaoPageState();
}

class _ThongBaoPageState extends State<ThongBaoPage> {
  final AppNotificationService _notificationService = AppNotificationService();
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 0;
      if (userId == 0) {
        throw Exception('Không tìm thấy userId nhà tuyển dụng');
      }

      final apiNotifs = (await _notificationService.getNtdNotifications(
        userId,
      )).map((item) => {...item, 'source': 'api'}).toList();
      final invitationNotifs = (await InvitationService.getNtdNotifications())
          .map((item) => {...item, 'source': 'invitation'})
          .toList();

      final merged = [...apiNotifs, ...invitationNotifs];
      merged.sort(
        (a, b) => _parseTime(b['time']).compareTo(_parseTime(a['time'])),
      );

      setState(() {
        _notifications = merged;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _notifications = [];
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _markAllRead() {
    setState(() {
      for (var n in _notifications) {
        n["unread"] = false;
      }
    });
    // Lưu lại
    final invitationNotifs = _notifications
        .where((n) => n['source'] == 'invitation')
        .toList();
    InvitationService.saveNtdNotifications(invitationNotifs);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã đánh dấu tất cả là đã đọc')),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'invite':
        return Icons.outgoing_mail;
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'new_cv':
        return Icons.person_add;
      case 'interview':
        return Icons.event_available;
      case 'warning':
        return Icons.warning;
      case 'status':
        return Icons.task_alt;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'invite':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'new_cv':
        return Colors.blue;
      case 'interview':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'status':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  DateTime _parseTime(dynamic value) {
    final raw = value?.toString() ?? '';
    return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _formatTime(dynamic value) {
    final raw = value?.toString() ?? '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw.isEmpty ? 'Vừa xong' : raw;

    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Thông báo",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00C853), Color(0xFF009688)],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Làm mới",
            onPressed: _loadNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.checklist, color: Colors.white),
            tooltip: "Đánh dấu đã đọc",
            onPressed: _markAllRead,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C853)),
            )
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              color: const Color(0xFF00C853),
              child: _error != null
                  ? ListView(
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    )
                  : _notifications.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            "Không có thông báo nào",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        var notif = _notifications[index];
                        final type = notif['type']?.toString() ?? 'default';
                        final iconData = _iconForType(type);
                        final color = _colorForType(type);

                        return Dismissible(
                          key: Key(notif["id"].toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (direction) {
                            setState(() => _notifications.removeAt(index));
                            // Lưu lại nếu là thông báo lời mời
                            final invitationNotifs = _notifications
                                .where((n) => n['source'] == 'invitation')
                                .toList();
                            InvitationService.saveNtdNotifications(
                              invitationNotifs,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Đã xóa thông báo")),
                            );
                          },
                          child: Container(
                            color: (notif["unread"] == true)
                                ? color.withValues(alpha: 0.05)
                                : Colors.white,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(15),
                              leading: Stack(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: color.withValues(
                                      alpha: 0.1,
                                    ),
                                    radius: 25,
                                    child: Icon(iconData, color: color),
                                  ),
                                  if (notif["unread"] == true)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              title: Text(
                                notif["title"]?.toString() ?? '',
                                style: TextStyle(
                                  fontWeight: (notif["unread"] == true)
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(notif["sub"]?.toString() ?? ''),
                                    const SizedBox(height: 5),
                                    Text(
                                      _formatTime(notif["time"]),
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                setState(() => notif["unread"] = false);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
