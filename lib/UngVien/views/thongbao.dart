import 'package:do_an_mobile/NTD/services/invitation_service.dart';
import 'package:do_an_mobile/UngVien/services/notification_service.dart';
import 'package:do_an_mobile/UngVien/views/ntd_uv.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'taikhoan.dart';
import 'taocv.dart';
import 'trangchu.dart';

class ThongBao extends StatefulWidget {
  const ThongBao({super.key});

  @override
  State<ThongBao> createState() => _ThongBaoState();
}

class _ThongBaoState extends State<ThongBao> {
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
        throw Exception('Không tìm thấy tài khoản ứng viên');
      }

      final apiNotifs = await _notificationService.getUngVienNotifications(
        userId,
      );
      final invitationNotifs = (await InvitationService.getUvInvitations())
          .map(_mapInvitationToNotification)
          .toList();

      final mergedMap = <String, Map<String, dynamic>>{};
      for (final item in [...apiNotifs, ...invitationNotifs]) {
        final key =
            '${item['idUngTuyen'] ?? item['id']}-${item['trangThai'] ?? item['type']}';
        mergedMap.putIfAbsent(key, () => item);
      }

      final merged = mergedMap.values.toList();
      merged.sort(
        (a, b) => _parseTime(b['time']).compareTo(_parseTime(a['time'])),
      );

      if (!mounted) return;
      setState(() {
        _notifications = merged;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _notifications = [];
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _mapInvitationToNotification(
    Map<String, dynamic> invitation,
  ) {
    final status = invitation['trangThai']?.toString() ?? 'Chờ phản hồi';
    final company = invitation['companyName']?.toString() ?? 'Nhà tuyển dụng';
    final jobTitle = invitation['jobTitle']?.toString() ?? 'vị trí phù hợp';
    final isPending = status == 'Chờ phản hồi';

    return {
      'id':
          'invite-${invitation['idUngTuyen'] ?? invitation['idCv'] ?? DateTime.now().microsecondsSinceEpoch}-$status',
      'idUngTuyen': invitation['idUngTuyen'],
      'trangThai': status,
      'title': isPending ? 'Bạn có lời mời mới' : 'Bạn đã phản hồi lời mời',
      'sub': '$company mời bạn trao đổi vị trí $jobTitle. Trạng thái: $status.',
      'time': invitation['thoiGian']?.toString() ?? '',
      'unread': isPending,
      'type': isPending
          ? 'invite'
          : (status == 'Đồng ý' || status == 'Đồng ý lời mời'
                ? 'accepted'
                : 'rejected'),
    };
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

  IconData _iconForType(String type) {
    return switch (type) {
      'accepted' => Icons.check_circle,
      'rejected' => Icons.cancel,
      'invite' => Icons.work_outline,
      'interview' => Icons.event_available,
      'new_cv' => Icons.description,
      _ => Icons.notifications,
    };
  }

  Color _colorForType(String type) {
    return switch (type) {
      'accepted' => Colors.green,
      'rejected' => Colors.red,
      'invite' => Colors.orange,
      'interview' => Colors.blue,
      'new_cv' => Colors.green,
      _ => Colors.grey,
    };
  }

  void _markAllRead() {
    setState(() {
      for (final item in _notifications) {
        item['unread'] = false;
      }
    });
  }

  void _goToTab(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TrangChu()),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TaoCV()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NTD_UV()),
      );
    } else if (index == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const TaiKhoan()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Thông báo'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: _loadNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.checklist),
            tooltip: 'Đánh dấu đã đọc',
            onPressed: _markAllRead,
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: _goToTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Tạo CV',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'NTD -> UV'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Thông báo',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green),
      );
    }

    if (_error != null) {
      return RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(
              child: Text(
                'Không có thông báo nào',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final item = _notifications[index];
          final type = item['type']?.toString() ?? '';
          final color = _colorForType(type);

          return _NotificationItem(
            title: item['title']?.toString() ?? '',
            content: item['sub']?.toString() ?? '',
            time: _formatTime(item['time']),
            unread: item['unread'] == true,
            icon: _iconForType(type),
            color: color,
            onTap: () => setState(() => item['unread'] = false),
          );
        },
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.title,
    required this.content,
    required this.time,
    required this.icon,
    required this.color,
    required this.onTap,
    this.unread = false,
  });

  final String title;
  final String content;
  final String time;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        color: unread ? color.withValues(alpha: 0.06) : Colors.white,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: unread ? FontWeight.bold : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(content, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 5),
                  Text(
                    time,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (unread)
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(top: 6),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
