import 'package:flutter/material.dart';

import '../services/application_history_service.dart';
import '../utils/experience_utils.dart';

class KinhNghiem extends StatefulWidget {
  const KinhNghiem({super.key});

  @override
  State<KinhNghiem> createState() => _KinhNghiemState();
}

class _KinhNghiemState extends State<KinhNghiem> {
  final ApplicationHistoryService _service = ApplicationHistoryService();
  final TextEditingController _positionCtrl = TextEditingController();
  final TextEditingController _companyCtrl = TextEditingController();
  final TextEditingController _fromCtrl = TextEditingController();
  final TextEditingController _toCtrl = TextEditingController();
  final TextEditingController _descriptionCtrl = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  Map<String, dynamic>? _cv;
  List<ExperienceEntry> _experiences = [];

  @override
  void initState() {
    super.initState();
    _loadExperience();
  }

  @override
  void dispose() {
    _positionCtrl.dispose();
    _companyCtrl.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExperience() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final cv = await _service.getLatestCv();
      if (!mounted) return;
      setState(() {
        _cv = cv;
        _experiences = ExperienceUtils.parse(
          cv?['kinhNghiem'] ?? cv?['kinh_nghiem'],
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openEditSheet() {
    if (_cv == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn cần tạo CV trước khi cập nhật kinh nghiệm'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final first = _experiences.isNotEmpty ? _experiences.first : null;
    _positionCtrl.text = first?.position == 'Kinh nghiệm / học tập'
        ? ''
        : first?.position ?? '';
    _companyCtrl.text = first?.company ?? '';
    _fromCtrl.text = first?.from ?? '';
    _toCtrl.text = first?.to ?? '';
    _descriptionCtrl.text = first?.description ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Cập nhật kinh nghiệm',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _input(_positionCtrl, 'Vị trí', Icons.badge_outlined),
                const SizedBox(height: 12),
                _input(_companyCtrl, 'Công ty', Icons.business_outlined),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _input(_fromCtrl, 'Từ', Icons.date_range)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _input(_toCtrl, 'Đến', Icons.event_available),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _input(
                  _descriptionCtrl,
                  'Mô tả công việc',
                  Icons.notes_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _isSaving ? null : _saveExperience,
                    child: Text(
                      _isSaving ? 'Đang lưu...' : 'Lưu kinh nghiệm',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _input(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _saveExperience() async {
    final position = _positionCtrl.text.trim();
    final company = _companyCtrl.text.trim();
    final description = _descriptionCtrl.text.trim();

    if (position.isEmpty && company.isEmpty && description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập ít nhất vị trí, công ty hoặc mô tả'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final encoded = ExperienceUtils.encodeSingle(
      position: position,
      company: company,
      from: _fromCtrl.text,
      to: _toCtrl.text,
      description: description,
    );

    try {
      await _service.updateMyExperience(encoded);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật kinh nghiệm làm việc'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadExperience();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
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
          'Kinh nghiệm làm việc',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _openEditSheet,
                icon: const Icon(Icons.edit, color: Colors.white),
                label: const Text(
                  'Cập nhật kinh nghiệm',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green),
      );
    }

    if (_error != null) {
      return _StateView(
        icon: Icons.error_outline,
        title: 'Không thể tải kinh nghiệm',
        subtitle: _error!,
        onRetry: _loadExperience,
      );
    }

    if (_cv == null) {
      return _StateView(
        icon: Icons.description_outlined,
        title: 'Chưa có CV',
        subtitle: 'Bạn cần tạo CV trước khi cập nhật kinh nghiệm làm việc.',
        onRetry: _loadExperience,
      );
    }

    if (_experiences.isEmpty) {
      return _StateView(
        icon: Icons.work_history_outlined,
        title: 'Chưa có kinh nghiệm',
        subtitle: 'Bấm Cập nhật kinh nghiệm để lưu dữ liệu vào CV của bạn.',
        onRetry: _loadExperience,
      );
    }

    return RefreshIndicator(
      color: Colors.green,
      onRefresh: _loadExperience,
      child: ListView.builder(
        itemCount: _experiences.length,
        itemBuilder: (context, index) {
          return TimelineItem(
            isFirst: index == 0,
            isLast: index == _experiences.length - 1,
            entry: _experiences[index],
          );
        },
      ),
    );
  }
}

class TimelineItem extends StatelessWidget {
  const TimelineItem({
    super.key,
    this.isFirst = false,
    this.isLast = false,
    required this.entry,
  });

  final bool isFirst;
  final bool isLast;
  final ExperienceEntry entry;

  @override
  Widget build(BuildContext context) {
    final descriptions = entry.descriptionLines;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            if (!isFirst) Container(width: 2, height: 20, color: Colors.green),
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast) Container(width: 2, height: 122, color: Colors.green),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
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
                  ),
                ),
                if (entry.company.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.company,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
                if (entry.timeRange.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.timeRange,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
                if (descriptions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ...descriptions.map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $line'),
                    ),
                  ),
                ],
              ],
            ),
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
      children: [
        const SizedBox(height: 80),
        Icon(icon, size: 58, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[700]),
          ),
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
