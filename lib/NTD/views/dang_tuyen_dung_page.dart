import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../UngVien/utils/api_constants.dart';

class DangTuyenDungPage extends StatefulWidget {
  const DangTuyenDungPage({super.key});

  @override
  State<DangTuyenDungPage> createState() => _DangTuyenDungPageState();
}

class _DangTuyenDungPageState extends State<DangTuyenDungPage> {
  String? _selectedCategory;
  String? _selectedKinhNghiem;
  String? _selectedHinhThuc;

  final List<String> _skills = [];

  final TextEditingController _skillCtrl = TextEditingController();
  final TextEditingController _tieuDeCtrl = TextEditingController();
  final TextEditingController _mucLuongCtrl = TextEditingController();
  final TextEditingController _diaDiemCtrl = TextEditingController();
  final TextEditingController _moTaCtrl = TextEditingController();
  final TextEditingController _yeuCauCtrl = TextEditingController();
  final TextEditingController _quyenLoiCtrl = TextEditingController();
  final TextEditingController _hanNopCtrl = TextEditingController();

  bool _isPublishing = false;

  @override
  void dispose() {
    _skillCtrl.dispose();
    _tieuDeCtrl.dispose();
    _mucLuongCtrl.dispose();
    _diaDiemCtrl.dispose();
    _moTaCtrl.dispose();
    _yeuCauCtrl.dispose();
    _quyenLoiCtrl.dispose();
    _hanNopCtrl.dispose();
    super.dispose();
  }

  void _addSkill() {
    final skill = _skillCtrl.text.trim();

    if (skill.isEmpty) return;

    setState(() {
      _skills.add(skill);
      _skillCtrl.clear();
    });
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );

    if (picked == null) return;

    setState(() {
      _hanNopCtrl.text =
          '${picked.year.toString().padLeft(4, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _publishJob() async {
    if (_isPublishing) return;

    FocusScope.of(context).unfocus();

    final tieuDe = _tieuDeCtrl.text.trim();
    final mucLuong = _mucLuongCtrl.text.trim();
    final diaDiem = _diaDiemCtrl.text.trim();
    final moTa = _moTaCtrl.text.trim();
    final yeuCau = _yeuCauCtrl.text.trim();
    final quyenLoi = _quyenLoiCtrl.text.trim();
    final hanNop = _hanNopCtrl.text.trim();

    if (tieuDe.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tiêu đề công việc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isPublishing = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? 0;

      if (userId == 0) {
        throw Exception('Không tìm thấy userId nhà tuyển dụng');
      }

      final url = '${ApiConstants.tinTuyenDung}/create-by-taikhoan/$userId';

      final skillText = _skills.isEmpty ? '' : _skills.join(', ');

      final fullYeuCau = [
        if (yeuCau.isNotEmpty) yeuCau,
        if (skillText.isNotEmpty) 'Kỹ năng: $skillText',
      ].join('\n');

      final body = {
        'tieuDe': tieuDe,
        'mucLuong': mucLuong.isNotEmpty ? mucLuong : 'Thỏa thuận',
        'diaDiem': diaDiem,
        'nganhNghe': _selectedCategory ?? 'Khác',
        'kinhNghiem': _selectedKinhNghiem ?? 'Không yêu cầu',
        'hinhThuc': _selectedHinhThuc ?? 'Toàn thời gian',
        'moTaCongViec': moTa,
        'yeuCau': fullYeuCau,
        'quyenLoi': quyenLoi,
        'hanNop': hanNop,
        'trangThai': 'Đang tuyển',
      };

      debugPrint('CREATE JOB URL: $url');
      debugPrint('CREATE JOB BODY: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      debugPrint('CREATE JOB STATUS: ${response.statusCode}');
      debugPrint('CREATE JOB RESPONSE: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Status: ${response.statusCode} | Body: ${response.body}',
        );
      }

      if (!mounted) return;

      setState(() {
        _isPublishing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Xuất bản tin thành công!'),
          backgroundColor: Colors.green,
        ),
      );

      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          Navigator.pop(context, true);
        }
      });
    } catch (e) {
      debugPrint('LỖI ĐĂNG TIN TUYỂN DỤNG: $e');

      if (!mounted) return;

      setState(() {
        _isPublishing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi xuất bản tin: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _saveDraft() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chức năng lưu nháp đang bảo trì'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF009688)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Tạo Tin Tuyển Dụng",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFormCard(
                          title: "1. Thông tin cơ bản",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Tiêu đề công việc"),
                              _buildTextField(
                                "VD: Nhân viên Telesales B2C",
                                controller: _tieuDeCtrl,
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel("Mức lương"),
                                        _buildTextField(
                                          "VD: 10 - 15 triệu",
                                          controller: _mucLuongCtrl,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel("Ngành nghề"),
                                        _buildDropdown(
                                          value: _selectedCategory,
                                          items: const [
                                            "Kinh doanh",
                                            "IT",
                                            "Marketing",
                                            "Giáo dục",
                                            "Kế toán",
                                            "Nhân sự",
                                            "Bán hàng",
                                            "Khác",
                                          ],
                                          hint: "Chọn...",
                                          onChanged: (val) {
                                            setState(() {
                                              _selectedCategory = val;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              _buildLabel("Địa điểm làm việc"),
                              _buildTextField(
                                "VD: 140 Lê Trọng Tấn, Tân Phú",
                                controller: _diaDiemCtrl,
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel("Kinh nghiệm"),
                                        _buildDropdown(
                                          value: _selectedKinhNghiem,
                                          items: const [
                                            "Không yêu cầu",
                                            "Dưới 1 năm",
                                            "1 năm",
                                            "2 năm",
                                            "3 năm",
                                            "Trên 5 năm",
                                          ],
                                          hint: "Chọn...",
                                          onChanged: (val) {
                                            setState(() {
                                              _selectedKinhNghiem = val;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel("Hình thức"),
                                        _buildDropdown(
                                          value: _selectedHinhThuc,
                                          items: const [
                                            "Toàn thời gian",
                                            "Bán thời gian",
                                            "Thực tập",
                                            "Freelance",
                                            "Remote",
                                          ],
                                          hint: "Chọn...",
                                          onChanged: (val) {
                                            setState(() {
                                              _selectedHinhThuc = val;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              _buildLabel("Hạn nộp"),
                              TextField(
                                controller: _hanNopCtrl,
                                readOnly: true,
                                onTap: _pickDeadline,
                                decoration: InputDecoration(
                                  hintText: "Chọn hạn nộp",
                                  suffixIcon: const Icon(
                                    Icons.calendar_month,
                                    color: Colors.green,
                                  ),
                                  hintStyle: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                  contentPadding: const EdgeInsets.all(15),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildFormCard(
                          title: "2. Kỹ năng & Tags",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTextField(
                                      "Nhập thẻ kỹ năng...",
                                      controller: _skillCtrl,
                                      onSubmitted: (_) => _addSkill(),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.add,
                                        color: Colors.white,
                                      ),
                                      onPressed: _addSkill,
                                    ),
                                  ),
                                ],
                              ),
                              if (_skills.isNotEmpty)
                                const SizedBox(height: 15),
                              if (_skills.isNotEmpty)
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: _skills.map((e) {
                                    return Chip(
                                      label: Text(e),
                                      deleteIconColor: Colors.red,
                                      onDeleted: () {
                                        setState(() {
                                          _skills.remove(e);
                                        });
                                      },
                                      backgroundColor: Colors.grey[200],
                                      side: BorderSide.none,
                                    );
                                  }).toList(),
                                ),
                            ],
                          ),
                        ),
                        _buildFormCard(
                          title: "3. Nội dung chi tiết",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel("Mô tả công việc"),
                              _buildTextField(
                                "Nhập mô tả...",
                                maxLines: 4,
                                controller: _moTaCtrl,
                              ),
                              const SizedBox(height: 15),
                              _buildLabel("Yêu cầu ứng viên"),
                              _buildTextField(
                                "Nhập yêu cầu bằng cấp, kinh nghiệm...",
                                maxLines: 4,
                                controller: _yeuCauCtrl,
                              ),
                              const SizedBox(height: 15),
                              _buildLabel("Quyền lợi được hưởng"),
                              _buildTextField(
                                "Nhập quyền lợi, bảo hiểm, thưởng...",
                                maxLines: 3,
                                controller: _quyenLoiCtrl,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.save_outlined, color: Colors.green),
                onPressed: _isPublishing ? null : _saveDraft,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isPublishing ? null : _publishJob,
                child: Text(
                  _isPublishing ? "ĐANG XUẤT BẢN..." : "XUẤT BẢN TIN",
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
  }

  Widget _buildFormCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 15, left: 15, right: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const Divider(height: 25),
          child,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint, {
    int maxLines = 1,
    TextEditingController? controller,
    Function(String)? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.all(15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.green),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(hint),
          items: items.map((e) {
            return DropdownMenuItem(value: e, child: Text(e));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
