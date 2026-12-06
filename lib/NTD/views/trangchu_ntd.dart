// lib/NTD/views/trangchu_ntd.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../UngVien/utils/api_constants.dart';
import 'dang_tuyen_dung_page.dart';
import 'danhsach_cv_page.dart';

class TrangChuNtdPage extends StatefulWidget {
  const TrangChuNtdPage({super.key});

  @override
  State<TrangChuNtdPage> createState() => _TrangChuNtdPageState();
}

class _TrangChuNtdPageState extends State<TrangChuNtdPage> {
  String searchText = '';
  String selectedFilter = 'Tất cả';

  bool _isLoading = true;
  String? _error;

  List<Map<String, dynamic>> _jobs = [];

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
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

      final url = '${ApiConstants.tinTuyenDung}/by-taikhoan/$userId';

      debugPrint('LOAD JOB NTD URL: $url');

      final res = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));

      debugPrint('LOAD JOB NTD STATUS: ${res.statusCode}');
      debugPrint('LOAD JOB NTD BODY: ${res.body}');

      if (res.statusCode != 200) {
        throw Exception('Status: ${res.statusCode} | Body: ${res.body}');
      }

      final decoded = jsonDecode(res.body);
      final List<dynamic> data = decoded is List ? decoded : [];

      if (!mounted) return;

      setState(() {
        _jobs = data.map((item) {
          final map = Map<String, dynamic>.from(item as Map);

          return {
            'idTin': map['idTin'] ?? map['id_tin'] ?? 0,
            'idNtd': map['idNtd'] ?? map['id_ntd'] ?? 0,
            'tieuDe': map['tieuDe'] ?? 'Chưa có tiêu đề',
            'tenCongTy': map['tenCongTy'] ?? '',
            'logo': map['logo'] ?? '',
            'moTaCongViec': map['moTaCongViec'] ?? '',
            'yeuCau': map['yeuCau'] ?? '',
            'quyenLoi': map['quyenLoi'] ?? '',
            'diaDiem': map['diaDiem'] ?? '',
            'mucLuong': map['mucLuong'] ?? '',
            'kinhNghiem': map['kinhNghiem'] ?? '',
            'hinhThuc': map['hinhThuc'] ?? '',
            'nganhNghe': map['nganhNghe'] ?? '',
            'kyNang': map['kyNang'] ?? map['yeuCau'] ?? '',
            'hanNop': map['hanNop'],
            'trangThai': _normalizeStatus(map['trangThai']),
            'ngayDang': map['ngayDang'],
            'soLuongCv': map['soLuongCv'] ?? 0,
          };
        }).toList();

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('LỖI LOAD JOB NTD: $e');

      if (!mounted) return;

      setState(() {
        _jobs = [];
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _normalizeStatus(dynamic value) {
    final status = value?.toString().trim() ?? '';

    if (status == 'Đang tuyển') return 'Đang mở';
    if (status == 'Đang mở') return 'Đang mở';
    if (status == 'Đã đóng') return 'Đã đóng';
    if (status == 'Ngừng tuyển') return 'Đã đóng';

    return status.isEmpty ? 'Đang mở' : status;
  }

  List<Map<String, dynamic>> get _filtered {
    return _jobs.where((job) {
      final trangThai = job['trangThai']?.toString() ?? '';
      final tieuDe = job['tieuDe']?.toString().toLowerCase() ?? '';
      final kyNang = job['kyNang']?.toString().toLowerCase() ?? '';
      final nganhNghe = job['nganhNghe']?.toString().toLowerCase() ?? '';
      final diaDiem = job['diaDiem']?.toString().toLowerCase() ?? '';

      final matchFilter =
          selectedFilter == 'Tất cả' ||
          (selectedFilter == 'Đang mở' && trangThai == 'Đang mở') ||
          (selectedFilter == 'Đã đóng' && trangThai == 'Đã đóng');

      final keyword = searchText.toLowerCase();

      final matchSearch =
          searchText.isEmpty ||
          tieuDe.contains(keyword) ||
          kyNang.contains(keyword) ||
          nganhNghe.contains(keyword) ||
          diaDiem.contains(keyword);

      return matchFilter && matchSearch;
    }).toList();
  }

  int get _totalCv {
    int total = 0;

    for (final job in _jobs) {
      final value = job['soLuongCv'];

      if (value is int) {
        total += value;
      } else {
        total += int.tryParse(value?.toString() ?? '0') ?? 0;
      }
    }

    return total;
  }

  Future<void> _goToCreateJob() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DangTuyenDungPage()),
    );

    if (result == true || result == null) {
      _loadJobs();
    }
  }

  void _goToManageCv(Map<String, dynamic> job) {
    final idTin = job['idTin'] ?? job['id_tin'] ?? 0;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DanhSachCvPage(idTinTuyenDung: int.tryParse(idTin.toString()) ?? 0),
      ),
    );
  }

  void _openSearch() {
    showSearch(
      context: context,
      delegate: _JobSearchDelegate(
        jobs: _jobs,
        onSelect: (job) {
          _goToManageCv(job);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 15,
              right: 15,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E20), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Quản lý tuyển dụng',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _openSearch,
                          icon: const Icon(Icons.search, size: 16),
                          label: const Text(
                            'Tìm kiếm',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853),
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
                          onPressed: _goToCreateJob,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text(
                            'Đăng tuyển',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) {
                    setState(() {
                      searchText = v;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Tìm tin đăng, ngành nghề, địa điểm...',
                    prefixIcon: const Icon(
                      Icons.manage_search,
                      color: Colors.green,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00C853)),
                  )
                : _error != null
                ? _ErrorView(error: _error!, onRetry: _loadJobs)
                : RefreshIndicator(
                    onRefresh: _loadJobs,
                    color: const Color(0xFF00C853),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              children: [
                                _statCard(
                                  'CV Mới',
                                  _totalCv.toString(),
                                  Colors.orange,
                                ),
                                const SizedBox(width: 10),
                                _statCard(
                                  'Đang mở',
                                  _jobs
                                      .where((j) => j['trangThai'] == 'Đang mở')
                                      .length
                                      .toString(),
                                  Colors.blue,
                                ),
                                const SizedBox(width: 10),
                                _statCard(
                                  'Tin đăng',
                                  _jobs.length.toString(),
                                  Colors.green,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.green,
                                  side: const BorderSide(color: Colors.green),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.all(15),
                                ),
                                onPressed: _goToCreateJob,
                                icon: const Icon(Icons.add_circle_outline),
                                label: const Text(
                                  'Tạo tin tuyển dụng mới',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Danh sách tin đăng (${_filtered.length})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    _filterChip('Tất cả'),
                                    _filterChip('Đang mở'),
                                    _filterChip('Đã đóng'),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          if (_filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 56,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Chưa có tin tuyển dụng nào',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._filtered.map((job) => _jobCard(job)),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String title) {
    final isSelected = selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _jobCard(Map<String, dynamic> job) {
    final trangThai = job['trangThai']?.toString() ?? 'Đang mở';
    final isActive = trangThai == 'Đang mở';

    final tieuDe = job['tieuDe']?.toString() ?? 'Chưa có tiêu đề';
    final nganhNghe = job['nganhNghe']?.toString() ?? '';
    final diaDiem = job['diaDiem']?.toString() ?? '';
    final mucLuong = job['mucLuong']?.toString() ?? '';
    final hanNop = job['hanNop']?.toString();
    final idTin = job['idTin'] ?? job['id_tin'] ?? 0;
    final cvCount = job['soLuongCv']?.toString() ?? '0';

    String hanDisplay = 'Chưa rõ';

    if (hanNop != null && hanNop.trim().isNotEmpty) {
      try {
        final dt = DateTime.parse(hanNop);
        hanDisplay =
            'Hạn: ${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      } catch (_) {
        hanDisplay = 'Hạn: $hanNop';
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: isActive ? Colors.green : Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.business_center, color: Colors.green),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tieuDe,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    if (nganhNghe.isNotEmpty)
                      Text(
                        'Ngành nghề: $nganhNghe',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (diaDiem.isNotEmpty)
                      Text(
                        'Địa điểm: $diaDiem',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (mucLuong.isNotEmpty)
                      Text(
                        'Lương: $mucLuong',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    cvCount,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const Text(
                    'CV',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trangThai,
                    style: TextStyle(
                      color: isActive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    hanDisplay,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                onPressed: () => _goToManageCv(job),
                child: const Text(
                  'Quản lý CV',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JobSearchDelegate extends SearchDelegate<String> {
  final List<Map<String, dynamic>> jobs;
  final void Function(Map<String, dynamic> job) onSelect;

  _JobSearchDelegate({required this.jobs, required this.onSelect});

  @override
  String get searchFieldLabel => 'Tìm tiêu đề, ngành nghề, địa điểm...';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final keyword = query.toLowerCase();

    final filtered = jobs.where((j) {
      final tieuDe = j['tieuDe']?.toString().toLowerCase() ?? '';
      final nganhNghe = j['nganhNghe']?.toString().toLowerCase() ?? '';
      final diaDiem = j['diaDiem']?.toString().toLowerCase() ?? '';
      final mucLuong = j['mucLuong']?.toString().toLowerCase() ?? '';

      return tieuDe.contains(keyword) ||
          nganhNghe.contains(keyword) ||
          diaDiem.contains(keyword) ||
          mucLuong.contains(keyword);
    }).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          'Không tìm thấy kết quả',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final job = filtered[i];

        return ListTile(
          leading: const Icon(Icons.work_outline, color: Colors.green),
          title: Text(
            job['tieuDe']?.toString() ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            job['nganhNghe']?.toString() ?? job['diaDiem']?.toString() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            close(context, '');
            onSelect(job);
          },
        );
      },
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
            const Text('Không thể tải dữ liệu'),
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
