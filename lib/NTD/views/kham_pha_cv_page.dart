// lib/NTD/views/kham_pha_cv_page.dart
import 'package:flutter/material.dart';
import '../services/ntd_cv_service.dart';
import '../services/invitation_service.dart';
import '../utils/ntd_cv_file_actions.dart';
import 'ungvien_detail_page.dart';

class KhamPhaCvPage extends StatefulWidget {
  const KhamPhaCvPage({super.key});
  @override
  State<KhamPhaCvPage> createState() => _KhamPhaCvPageState();
}

class _KhamPhaCvPageState extends State<KhamPhaCvPage> {
  final NtdCvService _service = NtdCvService();
  List<Map<String, dynamic>> _cvs = [];
  bool _isLoading = true;
  String? _error;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _service.getAllPublicCvs();
      setState(() => _cvs = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_search.isEmpty) return _cvs;
    final q = _search.toLowerCase();
    return _cvs.where((cv) {
      final vitri = cv['viTriUngTuyen']?.toString().toLowerCase() ?? '';
      final kyNang = cv['kyNang']?.toString().toLowerCase() ?? '';
      final tieuDe = cv['tieuDeCv']?.toString().toLowerCase() ?? '';
      return vitri.contains(q) || kyNang.contains(q) || tieuDe.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 15,
              right: 15,
              bottom: 16,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.explore, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    const Text(
                      'Khám phá ứng viên',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_cvs.length} CV',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Tìm theo vị trí, kỹ năng...',
                    prefixIcon: const Icon(Icons.search, color: Colors.green),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00C853)),
                  )
                : _error != null
                ? _buildError()
                : _filtered.isEmpty
                ? _buildEmpty()
                : RefreshIndicator(
                    onRefresh: _load,
                    color: const Color(0xFF00C853),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => _CvFeedCard(
                        cv: _filtered[i],
                        onViewProfile: () => _goToProfile(_filtered[i]),
                        onViewCv: () =>
                            NtdCvFileActions.preview(context, _filtered[i]),
                        onDownloadCv: () =>
                            NtdCvFileActions.download(context, _filtered[i]),
                        onSendInvitation: () => _sendInvitation(_filtered[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _goToProfile(Map<String, dynamic> cv) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UngVienDetailPage(cv: cv)),
    );
  }

  Future<void> _sendInvitation(Map<String, dynamic> cv) async {
    final hoTen = cv['hoTen']?.toString() ?? 'Ứng viên';
    final viTri = cv['viTriUngTuyen']?.toString() ?? 'Chưa cập nhật';
    final idCv = int.tryParse(
      cv['idCv']?.toString() ?? cv['id_cv']?.toString() ?? '',
    );

    if (idCv == null || idCv == 0) {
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

    if (selectedJob == null) return;

    final idTin = int.tryParse(
      selectedJob['idTin']?.toString() ??
          selectedJob['id_tin']?.toString() ??
          '',
    );

    if (idTin == null || idTin == 0) {
      if (!mounted) return;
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
        idCv: idCv,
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
        SnackBar(
          content: Text('Lỗi gửi lời mời: $e'),
          backgroundColor: Colors.red,
        ),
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

  Widget _buildError() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
          _error!,
          style: const TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00C853),
          ),
          onPressed: _load,
          child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );

  Widget _buildEmpty() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.people_outline, size: 56, color: Colors.grey),
        SizedBox(height: 12),
        Text('Chưa có ứng viên nào', style: TextStyle(color: Colors.grey)),
      ],
    ),
  );
}

// ─── Feed Card ───────────────────────────────────────────────────────────────

class _CvFeedCard extends StatelessWidget {
  const _CvFeedCard({
    required this.cv,
    required this.onViewProfile,
    required this.onViewCv,
    required this.onDownloadCv,
    required this.onSendInvitation,
  });
  final Map<String, dynamic> cv;
  final VoidCallback onViewProfile;
  final VoidCallback onViewCv;
  final VoidCallback onDownloadCv;
  final VoidCallback onSendInvitation;

  @override
  Widget build(BuildContext context) {
    final hoTen = cv['hoTen']?.toString() ?? '---';
    final viTri = cv['viTriUngTuyen']?.toString() ?? 'Chưa cập nhật';
    final tieuDe = cv['tieuDeCv']?.toString() ?? '';
    final kyNang = cv['kyNang']?.toString() ?? '';
    final mucTieu = cv['mucTieu']?.toString() ?? '';
    final ngayTao = cv['ngayTao']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header — avatar + info
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                // Avatar - có thể click để xem profile
                GestureDetector(
                  onTap: onViewProfile,
                  child: _Avatar(name: hoTen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: onViewProfile,
                              child: Text(
                                hoTen,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.green,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        viTri,
                        style: const TextStyle(
                          color: Color(0xFF00C853),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (tieuDe.isNotEmpty)
                        Text(
                          tieuDe,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Mục tiêu
          if (mucTieu.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                mucTieu,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
            ),

          // Kỹ năng chips
          if (kyNang.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: kyNang
                    .split(',')
                    .take(5)
                    .map((s) => _SkillChip(s.trim()))
                    .toList(),
              ),
            ),

          const SizedBox(height: 10),
          const Divider(height: 1),

          // Footer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ngayTao != null) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 13,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(ngayTao),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      IconButton(
                        tooltip: 'Xem CV',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: onViewCv,
                        icon: const Icon(
                          Icons.visibility_outlined,
                          color: Color(0xFF1B5E20),
                          size: 18,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tải CV',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: onDownloadCv,
                        icon: const Icon(
                          Icons.file_download_outlined,
                          color: Color(0xFF1B5E20),
                          size: 18,
                        ),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF00C853),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                        ),
                        onPressed: onViewProfile,
                        icon: const Icon(Icons.person_outline, size: 16),
                        label: const Text(
                          'Xem hồ sơ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed: onSendInvitation,
                        icon: const Icon(Icons.send, size: 14),
                        label: const Text(
                          'Mời',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    const double radius = 24;
    const double fontSize = 15;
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
        style: const TextStyle(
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
