import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:do_an_mobile/NTD/services/ntd_cv_service.dart';
import 'package:do_an_mobile/NTD/utils/ntd_cv_file_actions.dart';
import 'package:do_an_mobile/UngVien/utils/experience_utils.dart';

class DanhSachCvPage extends StatefulWidget {
  /// idTinTuyenDung truyền từ trangchu_ntd.dart khi bấm "Quản lý CV"
  /// Nếu chưa có id thật, mặc định = 0 để test
  final int idTinTuyenDung;

  const DanhSachCvPage({super.key, this.idTinTuyenDung = 0});

  @override
  State<DanhSachCvPage> createState() => _DanhSachCvPageState();
}

class _DanhSachCvPageState extends State<DanhSachCvPage> {
  final NtdCvService _service = NtdCvService();

  List<Map<String, dynamic>> _allCvs = [];
  Map<String, dynamic>? _selectedCv;
  bool _isLoading = true;
  String? _error;

  // Tab filter
  static const _tabs = ['Tất cả', 'Mới', 'Phỏng vấn', 'Đậu', 'Rớt'];
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadCvs();
  }

  Future<void> _loadCvs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final List<Map<String, dynamic>> list;
      if (widget.idTinTuyenDung == 0) {
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getInt('userId') ?? 0;
        if (userId == 0) {
          throw Exception('Không tìm thấy userId nhà tuyển dụng');
        }
        list = await _service.getCvsByNtdTaiKhoan(userId);
      } else {
        list = await _service.getCvsByTinTuyenDung(widget.idTinTuyenDung);
      }

      if (!mounted) return;

      setState(() {
        _allCvs = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_tabIndex == 0) return _allCvs;
    final statusMap = {
      1: ['Mới', 'Chờ duyệt', 'Chờ phản hồi', 'Đồng ý lời mời'],
      2: ['Phỏng vấn'],
      3: ['Đậu', 'Đạt', 'Đồng ý'],
      4: ['Rớt', 'Đã loại', 'Từ chối', 'Từ chối lời mời'],
    };
    return _allCvs
        .where(
          (cv) => (statusMap[_tabIndex] as List<String>).contains(
            cv['trangThaiUngTuyen'],
          ),
        )
        .toList();
  }

  int _countByTab(String tab) {
    if (tab == 'Tất cả') return _allCvs.length;

    final statusMap = {
      'Mới': ['Mới', 'Chờ duyệt', 'Chờ phản hồi', 'Đồng ý lời mời'],
      'Phỏng vấn': ['Phỏng vấn'],
      'Đậu': ['Đậu', 'Đạt', 'Đồng ý'],
      'Rớt': ['Rớt', 'Đã loại', 'Từ chối', 'Từ chối lời mời'],
    };

    final statuses = statusMap[tab] ?? [tab];

    return _allCvs
        .where((cv) => statuses.contains(cv['trangThaiUngTuyen']?.toString()))
        .length;
  }

  void _selectCv(Map<String, dynamic> cv) async {
    setState(() => _selectedCv = cv);
    try {
      final idCv = int.tryParse(cv['idCv']?.toString() ?? '');
      if (idCv != null) {
        final detail = await _service.getCvById(idCv);
        if (mounted) {
          setState(() {
            _selectedCv = {
              ...cv,
              ...detail,
              'idUngTuyen': cv['idUngTuyen'],
              'trangThaiUngTuyen': cv['trangThaiUngTuyen'],
            };
          });
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'Quản lý Hồ sơ CV',
            style: TextStyle(color: Colors.white),
          ),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF009688)],
              ),
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: _tabs
                .map((t) => Tab(text: '$t (${_countByTab(t)})'))
                .toList(),
            onTap: (i) => setState(() {
              _tabIndex = i;
              _selectedCv = null;
            }),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF00C853)),
      );
    }
    if (_error != null) {
      return _ErrorView(error: _error!, onRetry: _loadCvs);
    }

    final isWide = MediaQuery.of(context).size.width >= 700;

    if (isWide && _selectedCv != null) {
      // Layout tablet: danh sách | chi tiết
      return Row(
        children: [
          Expanded(flex: 5, child: _buildList()),
          Container(
            width: 360,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(left: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            child: _CvDetailPanel(
              cv: _selectedCv!,
              onClose: () => setState(() => _selectedCv = null),
              onStatusChanged: _loadCvs,
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        _buildList(),
        if (_selectedCv != null)
          _CvDetailModal(
            cv: _selectedCv!,
            onClose: () => setState(() => _selectedCv = null),
            onStatusChanged: _loadCvs,
          ),
      ],
    );
  }

  Widget _buildList() {
    final cvs = _filtered;
    if (cvs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open_outlined, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Text('Chưa có hồ sơ nào', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCvs,
      color: const Color(0xFF00C853),
      child: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: cvs.length,
        itemBuilder: (context, index) {
          final cv = cvs[index];
          return _CvCard(
            cv: cv,
            isSelected: _selectedCv?['idCv'] == cv['idCv'],
            onTap: () => _selectCv(cv),
          );
        },
      ),
    );
  }
}

// ─── CV Card ────────────────────────────────────────────────────────────────

class _CvCard extends StatelessWidget {
  const _CvCard({
    required this.cv,
    required this.onTap,
    this.isSelected = false,
  });

  final Map<String, dynamic> cv;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final hoTen = cv['hoTen']?.toString() ?? '---';
    final viTri = cv['viTriUngTuyen']?.toString() ?? 'Chưa cập nhật';
    final kyNang = cv['kyNang']?.toString() ?? '';
    final trangThai = cv['trangThaiUngTuyen']?.toString() ?? 'Mới';
    final ngayTao = cv['ngayTao']?.toString();
    final statusColor = _statusColor(trangThai);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF00C853) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Avatar initials
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF00C853),
                    child: Text(
                      _initials(hoTen),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                hoTen,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          viTri,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      trangThai,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              // Kỹ năng chips
              if (kyNang.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: kyNang
                      .split(',')
                      .take(4)
                      .map((s) => _SkillChip(label: s.trim()))
                      .toList(),
                ),
              ],
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (ngayTao != null)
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
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00C853),
                      side: const BorderSide(color: Color(0xFF00C853)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onTap,
                    child: const Text(
                      'Chi tiết & Đánh giá CV',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Đậu' || 'Đạt' || 'Đồng ý' || 'Đồng ý lời mời' => Colors.green,
      'Phỏng vấn' => Colors.blue,
      'Rớt' || 'Đã loại' || 'Từ chối' || 'Từ chối lời mời' => Colors.red,
      _ => Colors.orange,
    };
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    return parts
        .map((p) => p.isNotEmpty ? p[0] : '')
        .take(2)
        .join()
        .toUpperCase();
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

// ─── Detail Panel (tablet) ──────────────────────────────────────────────────

class _CvDetailPanel extends StatelessWidget {
  const _CvDetailPanel({
    required this.cv,
    required this.onClose,
    this.onStatusChanged,
  });
  final Map<String, dynamic> cv;
  final VoidCallback onClose;
  final VoidCallback? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
          ),
          child: Row(
            children: [
              const Text(
                'Chi tiết hồ sơ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close), onPressed: onClose),
            ],
          ),
        ),
        Expanded(
          child: _CvDetailContent(cv: cv, onStatusChanged: onStatusChanged),
        ),
      ],
    );
  }
}

// ─── Detail Modal (mobile) ──────────────────────────────────────────────────

class _CvDetailModal extends StatelessWidget {
  const _CvDetailModal({
    required this.cv,
    required this.onClose,
    this.onStatusChanged,
  });
  final Map<String, dynamic> cv;
  final VoidCallback onClose;
  final VoidCallback? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: Container(
          color: Colors.black45,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                height: MediaQuery.of(context).size.height * 0.85,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: _CvDetailContent(
                        cv: cv,
                        onStatusChanged: onStatusChanged,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Detail Content — dùng chung cho panel và modal ─────────────────────────

class _CvDetailContent extends StatefulWidget {
  const _CvDetailContent({required this.cv, this.onStatusChanged});
  final Map<String, dynamic> cv;
  final VoidCallback? onStatusChanged;

  @override
  State<_CvDetailContent> createState() => _CvDetailContentState();
}

class _CvDetailContentState extends State<_CvDetailContent> {
  int _tab = 0;
  int _rating = 0;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRatingAndNotes();
  }

  @override
  void didUpdateWidget(covariant _CvDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cv['idCv'] != widget.cv['idCv']) {
      _loadRatingAndNotes();
    }
  }

  Future<void> _loadRatingAndNotes() async {
    final idCvStr = widget.cv['idCv']?.toString() ?? '';
    if (idCvStr.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final String ratingsRaw = prefs.getString('ntd_cv_ratings') ?? '{}';
    final String notesRaw = prefs.getString('ntd_cv_notes') ?? '{}';

    final Map<String, dynamic> ratings = jsonDecode(ratingsRaw);
    final Map<String, dynamic> notes = jsonDecode(notesRaw);

    if (mounted) {
      setState(() {
        _rating = ratings[idCvStr] as int? ?? 0;
        _noteCtrl.text = notes[idCvStr]?.toString() ?? '';
      });
    }
  }

  Future<void> _saveRatingAndNotes() async {
    final idCvStr = widget.cv['idCv']?.toString() ?? '';
    if (idCvStr.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final String ratingsRaw = prefs.getString('ntd_cv_ratings') ?? '{}';
    final String notesRaw = prefs.getString('ntd_cv_notes') ?? '{}';

    final Map<String, dynamic> ratings = jsonDecode(ratingsRaw);
    final Map<String, dynamic> notes = jsonDecode(notesRaw);

    ratings[idCvStr] = _rating;
    notes[idCvStr] = _noteCtrl.text.trim();

    await prefs.setString('ntd_cv_ratings', jsonEncode(ratings));
    await prefs.setString('ntd_cv_notes', jsonEncode(notes));
  }

  Future<bool> _updateStatus(String newStatus) async {
    final idUngTuyen = int.tryParse(widget.cv['idUngTuyen']?.toString() ?? '');

    if (idUngTuyen == null || idUngTuyen == 0) {
      _showSnack('Không tìm thấy id ứng tuyển');
      return false;
    }

    try {
      final service = NtdCvService();

      await service.updateApplicationStatus(
        idUngTuyen: idUngTuyen,
        trangThai: newStatus,
      );

      if (widget.onStatusChanged != null) {
        widget.onStatusChanged!();
      }

      if (mounted) {
        setState(() {
          widget.cv['trangThaiUngTuyen'] = newStatus;
        });
      }

      return true;
    } catch (e) {
      _showSnack('Lỗi cập nhật trạng thái: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cv = widget.cv;
    final hoTen = cv['hoTen']?.toString() ?? '---';
    final viTri = cv['viTriUngTuyen']?.toString() ?? '';
    final email = cv['email']?.toString() ?? '---';
    final sdt = cv['soDienThoai']?.toString() ?? '---';
    final tieuDe = cv['tieuDeCv']?.toString() ?? 'CV';
    final currentStatus = cv['trangThaiUngTuyen']?.toString() ?? 'Mới';

    return Column(
      children: [
        // Header gradient
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00C853), Color(0xFF009688)],
            ),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white24,
                child: Text(
                  _initials(hoTen),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hoTen,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (viTri.isNotEmpty)
                Text(
                  viTri,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              const SizedBox(height: 4),
              Text(
                tieuDe,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),

        // Tabs
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _tabBtn('Chi tiết CV', 0),
            _tabBtn('Ghi chú & Đánh giá', 1),
            _tabBtn('File đính kèm', 2),
          ],
        ),

        // Tab content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: [
              _buildDetailTab(cv, email, sdt),
              _buildRatingTab(),
              _buildFileTab(cv, hoTen),
            ][_tab],
          ),
        ),

        // Action buttons
        Container(
          padding: const EdgeInsets.all(10),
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
          child: _buildDecisionActions(currentStatus),
        ),
      ],
    );
  }

  Widget _buildDecisionActions(String currentStatus) {
    final status = currentStatus.trim();

    if (_isFinalStatus(status)) {
      return _buildStatusNotice(
        icon: status == 'Đậu' || status == 'Đạt' || status == 'Đồng ý'
            ? Icons.check_circle_outline
            : Icons.cancel_outlined,
        color: status == 'Đậu' || status == 'Đạt' || status == 'Đồng ý'
            ? Colors.green
            : Colors.red,
        title: 'Đã chốt kết quả: $status',
        subtitle: 'Hồ sơ này không thể chuyển lại về phỏng vấn.',
      );
    }

    if (status == 'Chờ phản hồi') {
      return _buildStatusNotice(
        icon: Icons.outgoing_mail,
        color: Colors.orange,
        title: 'Đang chờ ứng viên phản hồi lời mời',
        subtitle: 'Bạn có thể xử lý CV sau khi ứng viên đồng ý lời mời.',
      );
    }

    if (status == 'Phỏng vấn') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                side: const BorderSide(color: Colors.red),
              ),
              onPressed: () async {
                final ok = await _updateStatus('Rớt');
                if (ok) _showSnack('Đã đánh dấu ứng viên rớt phỏng vấn.');
              },
              child: const Text(
                'RỚT',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              onPressed: () async {
                final ok = await _updateStatus('Đậu');
                if (ok) {
                  _showSnack(
                    'Đã đánh dấu ứng viên đậu phỏng vấn!',
                    success: true,
                  );
                }
              },
              child: const Text(
                'ĐẬU',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              side: const BorderSide(color: Colors.red),
            ),
            onPressed: () async {
              final ok = await _updateStatus('Từ chối');
              if (ok) _showSnack('Đã từ chối hồ sơ ứng viên này!');
            },
            child: const Text(
              'TỪ CHỐI',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C853),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
            onPressed: () async {
              final ok = await _updateStatus('Phỏng vấn');
              if (ok) {
                _showSnack('Đã hẹn phỏng vấn ứng viên này!', success: true);
              }
            },
            child: const Text(
              'HẸN PHỎNG VẤN',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusNotice({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTab(Map<String, dynamic> cv, String email, String sdt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow(Icons.phone_outlined, 'Điện thoại', sdt),
        _infoRow(Icons.email_outlined, 'Email', email),
        _infoRow(
          Icons.location_on_outlined,
          'Địa chỉ',
          cv['diaChi']?.toString() ?? '---',
        ),

        if (_isNotEmpty(cv['mucTieu']))
          _section('Mục tiêu nghề nghiệp', cv['mucTieu']),
        if (_isNotEmpty(cv['kyNang'])) _section('Kỹ năng', cv['kyNang']),
        if (_isNotEmpty(cv['hocVan']))
          _section(
            'Học vấn',
            '${cv['hocVan']}${_isNotEmpty(cv['moTaHocVan']) ? "\n${cv['moTaHocVan']}" : ""}',
          ),
        if (_isNotEmpty(cv['kinhNghiem']))
          _section(
            'Kinh nghiệm làm việc',
            ExperienceUtils.toDisplayText(cv['kinhNghiem']),
          ),
        if (_isNotEmpty(cv['chungChi'])) _section('Chứng chỉ', cv['chungChi']),
        if (_isNotEmpty(cv['hoatDong'])) _section('Hoạt động', cv['hoatDong']),
      ],
    );
  }

  Widget _buildRatingTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đánh giá của HR',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            5,
            (i) => IconButton(
              icon: Icon(
                i < _rating ? Icons.star : Icons.star_border,
                color: Colors.orange,
                size: 30,
              ),
              onPressed: () => setState(() => _rating = i + 1),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteCtrl,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Nhập ghi chú nội bộ về ứng viên này...',
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              await _saveRatingAndNotes();
              _showSnack('Đã lưu ghi chú nội bộ và đánh giá!');
            },
            child: const Text(
              'Lưu Ghi Chú',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileTab(Map<String, dynamic> cv, String hoTen) {
    final rawTitle = cv['tieuDeCv']?.toString().trim() ?? '';
    final fileName =
        '${(rawTitle.isNotEmpty ? rawTitle : 'CV_$hoTen').replaceAll(RegExp(r'\s+'), '_')}.pdf';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.picture_as_pdf, size: 56, color: Colors.red),
          const SizedBox(height: 10),
          Text(
            fileName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'PDF được tạo từ dữ liệu CV ứng viên hiện tại',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1B5E20),
                side: const BorderSide(color: Color(0xFF1B5E20)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => NtdCvFileActions.preview(context, cv),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text(
                'Xem CV',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[850],
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => NtdCvFileActions.download(context, cv),
              icon: const Icon(
                Icons.file_download,
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                'Tải CV PDF',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(String label, int index) {
    final active = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF00C853) : Colors.grey,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (active)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 2,
                width: 36,
                color: const Color(0xFF00C853),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, dynamic content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content.toString(),
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  bool _isNotEmpty(dynamic val) =>
      val != null && val.toString().trim().isNotEmpty;

  bool _isFinalStatus(String status) {
    return const {
      'Đậu',
      'Đạt',
      'Đồng ý',
      'Rớt',
      'Đã loại',
      'Từ chối',
      'Từ chối lời mời',
    }.contains(status);
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    return parts
        .map((p) => p.isNotEmpty ? p[0] : '')
        .take(2)
        .join()
        .toUpperCase();
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : null,
      ),
    );
  }
}

// ─── Widgets phụ ────────────────────────────────────────────────────────────

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              'Không thể tải dữ liệu',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            Text(
              error,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
              ),
              onPressed: onRetry,
              child: const Text(
                'Thử lại',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
