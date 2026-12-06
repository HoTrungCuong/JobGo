import 'package:flutter/material.dart';

import '../services/application_history_service.dart';
import '../utils/api_constants.dart';

class DSCTY extends StatefulWidget {
  const DSCTY({super.key});

  @override
  State<DSCTY> createState() => _DSCTYState();
}

class _DSCTYState extends State<DSCTY> {
  final ApplicationHistoryService _service = ApplicationHistoryService();

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _applications = [];

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await _service.getMyApplications();
      if (!mounted) return;
      setState(() => _applications = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Công ty đã ứng tuyển',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green),
      );
    }

    if (_error != null) {
      return _StateView(
        icon: Icons.error_outline,
        title: 'Không thể tải lịch sử ứng tuyển',
        subtitle: _error!,
        actionText: 'Thử lại',
        onAction: _loadApplications,
      );
    }

    if (_applications.isEmpty) {
      return _StateView(
        icon: Icons.business_center_outlined,
        title: 'Bạn chưa ứng tuyển tin nào',
        subtitle: 'Các công việc đã nộp CV sẽ xuất hiện tại đây.',
        actionText: 'Tải lại',
        onAction: _loadApplications,
      );
    }

    return RefreshIndicator(
      color: Colors.green,
      onRefresh: _loadApplications,
      child: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: _applications.length,
        itemBuilder: (context, index) =>
            JobCard(application: _applications[index]),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.application});

  final Map<String, dynamic> application;

  @override
  Widget build(BuildContext context) {
    final title = _value(['jobTitle', 'tieuDeTin'], 'Tin tuyển dụng');
    final company = _value(['companyName', 'tenCongTy'], 'Nhà tuyển dụng');
    final salary = _value(['salary', 'mucLuong'], 'Thỏa thuận');
    final location = _value(['location', 'diaDiem'], 'Chưa cập nhật');
    final time = _formatDate(_value(['ngayUngTuyen'], ''));
    final status = _value(['trangThai', 'trangThaiUngTuyen'], 'Mới');
    final result = _resultText(status);
    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CompanyLogo(logo: _value(['logo'], '')),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(company, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _InfoChip(icon: Icons.attach_money, text: salary),
              _InfoChip(icon: Icons.location_on, text: location),
              _InfoChip(icon: Icons.access_time, text: time),
            ],
          ),
          if (result != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(_resultIcon(status), color: statusColor, size: 19),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    result,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _value(List<String> keys, String fallback) {
    for (final key in keys) {
      final value = application[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return fallback;
  }

  String _formatDate(String value) {
    if (value.isEmpty) return 'Chưa cập nhật';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return value.length >= 10 ? value.substring(0, 10) : value;
    }
    return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Đậu' || 'Đạt' || 'Đồng ý' || 'Đồng ý lời mời' => Colors.green,
      'Phỏng vấn' => Colors.blue,
      'Rớt' || 'Đã loại' || 'Từ chối' || 'Từ chối lời mời' => Colors.red,
      'Chờ phản hồi' => Colors.deepPurple,
      _ => Colors.orange,
    };
  }

  String? _resultText(String status) {
    return switch (status) {
      'Phỏng vấn' => 'Nhà tuyển dụng đã hẹn phỏng vấn',
      'Đậu' || 'Đạt' || 'Đồng ý' => 'Bạn đã vượt qua vòng tuyển dụng',
      'Rớt' || 'Đã loại' || 'Từ chối' => 'CV chưa phù hợp với vị trí này',
      'Chờ phản hồi' => 'Bạn có lời mời đang chờ phản hồi',
      'Đồng ý lời mời' => 'Bạn đã đồng ý lời mời từ nhà tuyển dụng',
      'Từ chối lời mời' => 'Bạn đã từ chối lời mời này',
      _ => null,
    };
  }

  IconData _resultIcon(String status) {
    return switch (status) {
      'Đậu' || 'Đạt' || 'Đồng ý' || 'Đồng ý lời mời' => Icons.check_circle,
      'Rớt' || 'Đã loại' || 'Từ chối' || 'Từ chối lời mời' => Icons.cancel,
      'Phỏng vấn' => Icons.event_available,
      _ => Icons.info_outline,
    };
  }
}

class _CompanyLogo extends StatelessWidget {
  const _CompanyLogo({required this.logo});

  final String logo;

  @override
  Widget build(BuildContext context) {
    final imageUrl = _buildImageUrl(logo);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 52,
        height: 52,
        color: Colors.green[50],
        child: imageUrl.isEmpty
            ? const Icon(Icons.business, color: Colors.green, size: 30)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.business, color: Colors.green, size: 30),
              ),
      ),
    );
  }

  String _buildImageUrl(String value) {
    if (value.trim().isEmpty) return '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final serverUrl = ApiConstants.baseUrl.replaceAll('/api', '');
    if (value.startsWith('/')) return '$serverUrl$value';
    return '$serverUrl/$value';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey[800]),
          ),
        ),
      ],
    );
  }
}

class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionText;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 58, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: onAction,
              child: Text(
                actionText,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
