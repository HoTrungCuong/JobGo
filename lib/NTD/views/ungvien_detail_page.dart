import 'package:flutter/material.dart';
import 'package:do_an_mobile/UngVien/services/application_history_service.dart';
import 'package:do_an_mobile/UngVien/utils/experience_utils.dart';
import '../services/invitation_service.dart';
import '../utils/ntd_cv_file_actions.dart';

class UngVienDetailPage extends StatefulWidget {
  final Map<String, dynamic> cv;
  const UngVienDetailPage({super.key, required this.cv});

  @override
  State<UngVienDetailPage> createState() => _UngVienDetailPageState();
}

class _UngVienDetailPageState extends State<UngVienDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApplicationHistoryService _historyService = ApplicationHistoryService();
  bool _isLoadingHistory = true;
  String? _historyError;
  List<Map<String, dynamic>> _applicationHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadApplicationHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cv = widget.cv;
    final hoTen = cv['hoTen']?.toString() ?? '---';
    final viTri = cv['viTriUngTuyen']?.toString() ?? 'Chưa cập nhật';
    final kyNang = cv['kyNang']?.toString() ?? '';
    final kinhNghiem = cv['kinhNghiem']?.toString() ?? '';
    final email = cv['email']?.toString() ?? '';
    final sdt = cv['soDienThoai']?.toString() ?? '';
    final diaChi = cv['diaChi']?.toString() ?? '';
    final ngaySinh = cv['ngaySinh']?.toString() ?? '';
    final idCv =
        cv['idCv']?.toString() ??
        cv['id_cv']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Chi tiết Hồ sơ',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        tooltip: 'Gửi lời mời',
                        onPressed: () => _sendInvitation(idCv, hoTen, viTri),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _Avatar(name: hoTen, radius: 40, fontSize: 24),
                      const SizedBox(height: 10),
                      Text(
                        hoTen,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        viTri,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (sdt.isNotEmpty)
                        _contactRow(Icons.phone_outlined, 'Điện thoại', sdt),
                      if (email.isNotEmpty)
                        _contactRow(Icons.email_outlined, 'Email', email),
                      if (diaChi.isNotEmpty)
                        _contactRow(
                          Icons.location_on_outlined,
                          'Địa chỉ',
                          diaChi,
                        ),
                      if (ngaySinh.isNotEmpty)
                        _contactRow(Icons.cake_outlined, 'Ngày sinh', ngaySinh),
                      if (kyNang.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: kyNang
                              .split(',')
                              .take(6)
                              .map((s) => _SkillChip(s.trim()))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1B5E20),
                                side: const BorderSide(
                                  color: Color(0xFF1B5E20),
                                ),
                              ),
                              onPressed: () =>
                                  NtdCvFileActions.preview(context, cv),
                              icon: const Icon(
                                Icons.visibility_outlined,
                                size: 18,
                              ),
                              label: const Text('Xem CV'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1B5E20),
                                side: const BorderSide(
                                  color: Color(0xFF1B5E20),
                                ),
                              ),
                              onPressed: () =>
                                  NtdCvFileActions.download(context, cv),
                              icon: const Icon(
                                Icons.file_download_outlined,
                                size: 18,
                              ),
                              label: const Text('Tải CV'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        labelColor: const Color(0xFF1B5E20),
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: const Color(0xFF00C853),
                        indicatorWeight: 3,
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        tabs: const [
                          Tab(text: 'Công ty đã ứng tuyển'),
                          Tab(text: 'Kinh nghiệm'),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildCompaniesTab(),
                      _buildExperienceTab(kinhNghiem),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _sendInvitation(idCv, hoTen, viTri),
            icon: const Icon(Icons.send),
            label: const Text(
              'Gửi lời mời ứng viên',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  int _currentCvId() {
    return int.tryParse(
          widget.cv['idCv']?.toString() ?? widget.cv['id_cv']?.toString() ?? '',
        ) ??
        0;
  }

  Future<void> _loadApplicationHistory() async {
    final idCv = _currentCvId();
    if (idCv == 0) {
      setState(() {
        _isLoadingHistory = false;
        _applicationHistory = [];
      });
      return;
    }

    setState(() {
      _isLoadingHistory = true;
      _historyError = null;
    });

    try {
      final items = await _historyService.getApplicationsByCv(idCv);
      if (!mounted) return;
      setState(() => _applicationHistory = items);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _historyError = e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isLoadingHistory = false);
    }
  }

  Widget _contactRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompaniesTab() {
    if (_isLoadingHistory) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green),
      );
    }

    if (_historyError != null) {
      return _HistoryStateView(
        icon: Icons.error_outline,
        title: 'Không thể tải lịch sử ứng tuyển',
        subtitle: _historyError!,
        onRetry: _loadApplicationHistory,
      );
    }

    if (_applicationHistory.isEmpty) {
      return _HistoryStateView(
        icon: Icons.business_outlined,
        title: 'Chưa có thông tin ứng tuyển',
        subtitle: 'Ứng viên chưa có lịch sử ứng tuyển trong hệ thống.',
        onRetry: _loadApplicationHistory,
      );
    }

    return RefreshIndicator(
      color: Colors.green,
      onRefresh: _loadApplicationHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: _applicationHistory.length,
        itemBuilder: (_, i) {
          final item = _applicationHistory[i];
          final company = _historyValue(item, [
            'companyName',
            'tenCongTy',
          ], 'Nhà tuyển dụng');
          final title = _historyValue(item, [
            'jobTitle',
            'tieuDeTin',
          ], 'Tin tuyển dụng');
          final status = _historyValue(item, [
            'trangThai',
            'trangThaiUngTuyen',
          ], 'Mới');
          final time = _formatHistoryDate(
            _historyValue(item, ['ngayUngTuyen'], ''),
          );
          final color = _statusColor(status);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.business, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        company,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            time,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '• $status',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _historyValue(
    Map<String, dynamic> item,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return fallback;
  }

  String _formatHistoryDate(String value) {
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

  Widget _buildExperienceTab(String kinhNghiem) {
    final entries = ExperienceUtils.parse(kinhNghiem);

    if (entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_edu_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              'Chưa có kinh nghiệm làm việc',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: entries.length,
      itemBuilder: (context, index) => _buildExperienceCard(entries[index]),
    );
  }

  Widget _buildExperienceCard(ExperienceEntry entry) {
    final descriptions = entry.descriptionLines;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.work_history, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.position.isEmpty
                          ? 'Kinh nghiệm làm việc'
                          : entry.position,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    if (entry.company.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        entry.company,
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                    ],
                    if (entry.timeRange.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        entry.timeRange,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (descriptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...descriptions.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '• $line',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _sendInvitation(String idCv, String hoTen, String viTri) async {
    final parsedIdCv = int.tryParse(idCv);
    if (parsedIdCv == null || parsedIdCv == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không tìm thấy mã CV để gửi lời mời'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    List<Map<String, dynamic>> jobs;
    try {
      jobs = await InvitationService.getRecruiterJobs();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không tải được tin tuyển dụng: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (jobs.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn cần có ít nhất một tin tuyển dụng đang mở'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final selectedJob = await _showInviteDialog(
      jobs: jobs,
      hoTen: hoTen,
      viTri: viTri,
    );

    if (selectedJob == null || !mounted) return;

    final idTin = int.tryParse(
      selectedJob['idTin']?.toString() ??
          selectedJob['id_tin']?.toString() ??
          '',
    );

    if (idTin == null || idTin == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tin tuyển dụng được chọn không hợp lệ'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final result = await InvitationService.sendInvitation(
        idCv: parsedIdCv,
        idTin: idTin,
      );

      if (!mounted) return;
      final jobTitle =
          result['jobTitle']?.toString() ??
          selectedJob['tieuDe']?.toString() ??
          'vị trí đã chọn';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('Đã gửi lời mời $jobTitle đến $hoTen')),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<Map<String, dynamic>?> _showInviteDialog({
    required List<Map<String, dynamic>> jobs,
    required String hoTen,
    required String viTri,
  }) async {
    var selectedJob = jobs.first;

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Row(
                children: [
                  Icon(Icons.send, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    'Gửi lời mời',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hoTen,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(viTri, style: const TextStyle(color: Colors.green)),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<Map<String, dynamic>>(
                    initialValue: selectedJob,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Chọn tin tuyển dụng',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: jobs.map((job) {
                      final title =
                          job['tieuDe']?.toString() ?? 'Tin tuyển dụng';
                      final location = job['diaDiem']?.toString() ?? '';
                      return DropdownMenuItem(
                        value: job,
                        child: Text(
                          location.isEmpty ? title : '$title - $location',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (job) {
                      if (job != null) {
                        setDialogState(() => selectedJob = job);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () => Navigator.pop(ctx, selectedJob),
                  child: const Text(
                    'Gửi lời mời',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _HistoryStateView extends StatelessWidget {
  const _HistoryStateView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 70),
        Icon(icon, size: 54, color: Colors.grey),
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
        Center(
          child: OutlinedButton(
            onPressed: onRetry,
            child: const Text('Tải lại'),
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.radius = 24, this.fontSize = 15});
  final String name;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(' ');
    final initials = parts
        .map((p) => p.isNotEmpty ? p[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF00C853),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
        ),
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.green[50],
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.green.shade200),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 11, color: Color(0xFF00C853)),
    ),
  );
}
