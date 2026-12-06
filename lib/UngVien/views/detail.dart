import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:do_an_mobile/UngVien/views/trangchu.dart';
import 'package:do_an_mobile/UngVien/utils/api_constants.dart';

class JobDetailPage extends StatefulWidget {
  final String idTin;
  final String idNtd;
  final String title;
  final String company;
  final String logo;
  final String salary;
  final String location;
  final String experience;
  final String jobType;
  final String category;
  final String deadline;
  final String createdAt;
  final String status;
  final String description;
  final String requirement;
  final String benefit;

  const JobDetailPage({
    super.key,
    this.idTin = '',
    this.idNtd = '',
    required this.title,
    required this.company,
    this.logo = '',
    required this.salary,
    required this.location,
    this.experience = '',
    this.jobType = '',
    this.category = '',
    this.deadline = '',
    this.createdAt = '',
    this.status = '',
    this.description = '',
    this.requirement = '',
    this.benefit = '',
  });

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage>
    with SingleTickerProviderStateMixin {
  int tabIndex = 0;

  String _formatDate(String value) {
    if (value.trim().isEmpty) return 'Chưa cập nhật';
    if (value.length >= 10) return value.substring(0, 10);
    return value;
  }

  String _buildImageUrl(String logo) {
    if (logo.trim().isEmpty) return "";

    if (logo.startsWith("http://") || logo.startsWith("https://")) {
      return logo;
    }

    final serverUrl = ApiConstants.baseUrl.replaceAll("/api", "");

    if (logo.startsWith("/")) {
      return "$serverUrl$logo";
    }

    return "$serverUrl/$logo";
  }

  Widget _buildCompanyLogo() {
    final imageUrl = _buildImageUrl(widget.logo);

    if (imageUrl.isEmpty) {
      return const Icon(Icons.business, color: Colors.green, size: 60);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl,
        height: 60,
        width: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.business, color: Colors.green, size: 60);
        },
      ),
    );
  }

  List<String> _splitText(String value) {
    if (value.trim().isEmpty) {
      return ['Chưa cập nhật'];
    }

    final normalized = value
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(';', '\n');

    final lines = normalized
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return [value.trim()];
    }

    return lines;
  }

  void _openApplyPage() {
    final idTinInt = int.tryParse(widget.idTin) ?? 0;

    if (idTinInt == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không tìm thấy mã tin tuyển dụng'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ApplyCvPage(
          idTin: widget.idTin,
          idNtd: widget.idNtd,
          jobTitle: widget.title,
          company: widget.company,
        ),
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
                    IconButton(
                      icon: const Icon(Icons.more_horiz, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: _buildCompanyLogo(),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.all(15),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.company,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  infoItem(
                                    Icons.attach_money,
                                    "Mức lương",
                                    widget.salary.isEmpty
                                        ? "Thỏa thuận"
                                        : widget.salary,
                                  ),
                                  infoItem(
                                    Icons.location_on,
                                    "Địa điểm",
                                    widget.location.isEmpty
                                        ? "Chưa cập nhật"
                                        : widget.location,
                                  ),
                                  infoItem(
                                    Icons.star,
                                    "Kinh nghiệm",
                                    widget.experience.isEmpty
                                        ? "Không yêu cầu"
                                        : widget.experience,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            tabItem("Thông tin", 0),
                            tabItem("Công ty", 1),
                            tabItem("Tổng quan", 2),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (tabIndex == 0) buildInfoTab(),
                        if (tabIndex == 1) buildCompanyTab(),
                        if (tabIndex == 2) buildLevelTab(),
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
        color: Colors.white,
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.green),
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _openApplyPage,
                child: const Text(
                  "Ứng tuyển ngay",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tabItem(String title, int index) {
    return GestureDetector(
      onTap: () => setState(() => tabIndex = index),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: tabIndex == index ? Colors.green : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (tabIndex == index)
            Container(
              margin: const EdgeInsets.only(top: 5),
              height: 2,
              width: 40,
              color: Colors.green,
            ),
        ],
      ),
    );
  }

  Widget buildInfoTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        wrapChips([
          widget.category.isEmpty
              ? "Chưa cập nhật ngành nghề"
              : widget.category,
          widget.jobType.isEmpty ? "Chưa cập nhật hình thức" : widget.jobType,
          widget.experience.isEmpty
              ? "Không yêu cầu kinh nghiệm"
              : widget.experience,
          widget.salary.isEmpty ? "Thỏa thuận" : widget.salary,
          widget.location.isEmpty ? "Chưa cập nhật địa điểm" : widget.location,
        ]),
        buildSection("Mô tả công việc", _splitText(widget.description)),
        buildSection("Yêu cầu ứng viên", _splitText(widget.requirement)),
        buildSection("Quyền lợi", _splitText(widget.benefit)),
      ],
    );
  }

  Widget buildCompanyTab() {
    return Column(
      children: [
        buildSection("Thông tin công ty", [
          "Tên công ty: ${widget.company}",
          "Mã nhà tuyển dụng: ${widget.idNtd.isEmpty ? 'Chưa cập nhật' : widget.idNtd}",
          "Địa điểm làm việc: ${widget.location.isEmpty ? 'Chưa cập nhật' : widget.location}",
        ]),
      ],
    );
  }

  Widget buildLevelTab() {
    return Column(
      children: [
        buildSection("Thông tin chung", [
          "Mã tin tuyển dụng: ${widget.idTin.isEmpty ? 'Chưa cập nhật' : widget.idTin}",
          "Ngành nghề: ${widget.category.isEmpty ? 'Chưa cập nhật' : widget.category}",
          "Hình thức: ${widget.jobType.isEmpty ? 'Chưa cập nhật' : widget.jobType}",
          "Kinh nghiệm: ${widget.experience.isEmpty ? 'Không yêu cầu' : widget.experience}",
          "Mức lương: ${widget.salary.isEmpty ? 'Thỏa thuận' : widget.salary}",
          "Hạn nộp: ${_formatDate(widget.deadline)}",
          "Ngày đăng: ${_formatDate(widget.createdAt)}",
          "Trạng thái: ${widget.status.isEmpty ? 'Chưa cập nhật' : widget.status}",
        ]),
      ],
    );
  }

  Widget wrapChips(List<String> items) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map(
              (e) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(e),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget buildSection(String title, List<String> items) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text("• $e"),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoItem(IconData icon, String title, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ApplyCvPage extends StatefulWidget {
  final String idTin;
  final String idNtd;
  final String jobTitle;
  final String company;

  const ApplyCvPage({
    super.key,
    required this.idTin,
    required this.idNtd,
    required this.jobTitle,
    required this.company,
  });

  @override
  State<ApplyCvPage> createState() => _ApplyCvPageState();
}

class _ApplyCvPageState extends State<ApplyCvPage> {
  int tabIndex = 0;
  bool isSubmitting = false;

  Uint8List? avatarBytes;
  String? cvFileName;
  PlatformFile? cvFile;

  final TextEditingController hoTenController = TextEditingController();
  final TextEditingController soDienThoaiController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final List<TextEditingController> kyNangControllers = [
    TextEditingController(),
  ];

  final List<TextEditingController> hocTapKinhNghiemControllers = [
    TextEditingController(),
  ];

  @override
  void initState() {
    super.initState();
    _loadLocalUserInfo();
  }

  Future<void> _loadLocalUserInfo() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      hoTenController.text = prefs.getString('userName') ?? '';
      emailController.text = prefs.getString('userEmail') ?? '';
      soDienThoaiController.text = prefs.getString('userPhone') ?? '';
    });
  }

  @override
  void dispose() {
    hoTenController.dispose();
    soDienThoaiController.dispose();
    emailController.dispose();

    for (final controller in kyNangControllers) {
      controller.dispose();
    }

    for (final controller in hocTapKinhNghiemControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    setState(() {
      avatarBytes = result.files.first.bytes;
    });
  }

  Future<void> pickCvFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: false,
    );

    if (result == null || result.files.isEmpty) return;

    setState(() {
      cvFile = result.files.first;
      cvFileName = result.files.first.name;
    });
  }

  void addKyNang() {
    setState(() {
      kyNangControllers.add(TextEditingController());
    });
  }

  void removeKyNang(int index) {
    if (kyNangControllers.length == 1) return;

    setState(() {
      kyNangControllers[index].dispose();
      kyNangControllers.removeAt(index);
    });
  }

  void addHocTapKinhNghiem() {
    setState(() {
      hocTapKinhNghiemControllers.add(TextEditingController());
    });
  }

  void removeHocTapKinhNghiem(int index) {
    if (hocTapKinhNghiemControllers.length == 1) return;

    setState(() {
      hocTapKinhNghiemControllers[index].dispose();
      hocTapKinhNghiemControllers.removeAt(index);
    });
  }

  Future<int> _getOrCreateCvId() async {
    final prefs = await SharedPreferences.getInstance();

    final savedIdCv =
        prefs.getInt('idCv') ??
        prefs.getInt('selectedCvId') ??
        prefs.getInt('currentCvId') ??
        prefs.getInt('cvId') ??
        0;

    if (savedIdCv != 0) {
      return savedIdCv;
    }

    final userId = prefs.getInt('userId') ?? 0;

    if (userId == 0) {
      throw Exception('Không tìm thấy tài khoản ứng viên');
    }

    try {
      final latestUrl = '${ApiConstants.hoSoCv}/latest-by-taikhoan/$userId';

      debugPrint('GET LATEST CV URL: $latestUrl');

      final latestResponse = await http.get(
        Uri.parse(latestUrl),
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('GET LATEST CV STATUS: ${latestResponse.statusCode}');
      debugPrint('GET LATEST CV BODY: ${latestResponse.body}');

      if (latestResponse.statusCode == 200) {
        final data = jsonDecode(latestResponse.body);
        final idCv = int.tryParse(data['idCv']?.toString() ?? '0') ?? 0;

        if (idCv != 0) {
          await prefs.setInt('idCv', idCv);
          return idCv;
        }
      }
    } catch (e) {
      debugPrint('KHÔNG LẤY ĐƯỢC CV MỚI NHẤT: $e');
    }

    return await _createCvFromApplyForm(userId);
  }

  Future<int> _createCvFromApplyForm(int userId) async {
    final hoTen = hoTenController.text.trim();
    final soDienThoai = soDienThoaiController.text.trim();
    final email = emailController.text.trim();

    final kyNang = kyNangControllers
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .join(', ');

    final hocTapKinhNghiem = hocTapKinhNghiemControllers
        .map((c) => c.text.trim())
        .where((e) => e.isNotEmpty)
        .join('\n');

    if (hoTen.isEmpty) {
      throw Exception('Vui lòng nhập họ tên');
    }

    if (soDienThoai.isEmpty) {
      throw Exception('Vui lòng nhập số điện thoại');
    }

    if (email.isEmpty) {
      throw Exception('Vui lòng nhập email');
    }

    final url = '${ApiConstants.hoSoCv}/create-by-taikhoan/$userId';

    final body = {
      'loaiMauCv': 'simple',
      'tieuDeCv': 'CV ứng tuyển ${widget.jobTitle}',
      'anhCv': cvFileName ?? '',
      'mucTieu': 'Ứng tuyển vị trí ${widget.jobTitle} tại ${widget.company}',
      'hocVan': hocTapKinhNghiem,
      'moTaHocVan': '',
      'kinhNghiem': hocTapKinhNghiem,
      'kyNang': kyNang,
      'soThich': '',
      'chungChi': '',
      'danhHieu': '',
      'hoatDong': '',
      'nganhNghe': widget.jobTitle,
      'trangThaiTimViec': true,
      'trangThai': true,
      'hoTen': hoTen,
      'soDienThoai': soDienThoai,
      'email': email,
    };

    debugPrint('CREATE CV URL: $url');
    debugPrint('CREATE CV BODY: ${jsonEncode(body)}');

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    debugPrint('CREATE CV STATUS: ${response.statusCode}');
    debugPrint('CREATE CV RESPONSE: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Không tạo được CV. Status: ${response.statusCode} | Body: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    final idCv = int.tryParse(data['idCv']?.toString() ?? '0') ?? 0;

    if (idCv == 0) {
      throw Exception('API tạo CV thành công nhưng không trả về idCv');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('idCv', idCv);

    return idCv;
  }

  Future<void> submitCv() async {
    if (isSubmitting) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isSubmitting = true;
    });

    try {
      final idTin = int.tryParse(widget.idTin) ?? 0;

      if (idTin == 0) {
        throw Exception('Không tìm thấy mã tin tuyển dụng');
      }

      final idCv = await _getOrCreateCvId();

      if (idCv == 0) {
        throw Exception('Không tìm thấy CV');
      }

      final url = '${ApiConstants.ungTuyen}/apply';

      final body = {'idTin': idTin, 'idCv': idCv};

      debugPrint('APPLY URL: $url');
      debugPrint('APPLY BODY: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      debugPrint('APPLY STATUS: ${response.statusCode}');
      debugPrint('APPLY RESPONSE: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Status: ${response.statusCode} | Body: ${response.body}',
        );
      }

      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showMaterialBanner(
        MaterialBanner(
          backgroundColor: Colors.green,
          content: const Text(
            "CV của bạn đã được gửi đi",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          leading: const Icon(Icons.check_circle, color: Colors.white),
          actions: [
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              },
              child: const Text("Đóng", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;

        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const TrangChu()),
          (route) => false,
        );
      });
    } catch (e) {
      debugPrint('LỖI ỨNG TUYỂN: $e');

      if (!mounted) return;

      setState(() {
        isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi ứng tuyển: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [
          Container(
            height: 190,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00C853), Color(0xFF009688)],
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
                          "Chi tiết Hồ sơ",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        buildHeaderCard(),
                        const SizedBox(height: 20),
                        buildTabs(),
                        const SizedBox(height: 15),
                        if (tabIndex == 0) buildCvDetailTab(),
                        if (tabIndex == 1) buildAttachmentTab(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeaderCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: pickAvatar,
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Colors.green,
              backgroundImage: avatarBytes != null
                  ? MemoryImage(avatarBytes!)
                  : null,
              child: avatarBytes == null
                  ? const Icon(Icons.person, size: 45, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Bấm vào avatar để tải ảnh lên",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          buildTextField(
            controller: hoTenController,
            label: "Họ tên",
            icon: Icons.person,
          ),
          const SizedBox(height: 12),
          buildTextField(
            controller: soDienThoaiController,
            label: "Số điện thoại",
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          buildTextField(
            controller: emailController,
            label: "Email",
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget buildTabs() {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          applyTabItem("Chi tiết CV", 0),
          applyTabItem("File đính kèm", 1),
        ],
      ),
    );
  }

  Widget applyTabItem(String title, int index) {
    final bool selected = tabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          tabIndex = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: selected ? Colors.green : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          if (selected) Container(height: 2, width: 55, color: Colors.green),
        ],
      ),
    );
  }

  Widget buildCvDetailTab() {
    return Column(
      children: [
        buildDynamicSection(
          title: "Kỹ năng",
          controllers: kyNangControllers,
          hintText: "Nhập kỹ năng",
          onAdd: addKyNang,
          onRemove: removeKyNang,
        ),
        buildDynamicSection(
          title: "Học tập và kinh nghiệm",
          controllers: hocTapKinhNghiemControllers,
          hintText: "Nhập học tập / kinh nghiệm",
          onAdd: addHocTapKinhNghiem,
          onRemove: removeHocTapKinhNghiem,
          maxLines: 3,
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isSubmitting ? Colors.grey : Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: isSubmitting ? null : submitCv,
            child: Text(
              isSubmitting ? "ĐANG GỬI..." : "ỨNG TUYỂN NGAY",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildAttachmentTab() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "File đính kèm",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                const Icon(Icons.upload_file, color: Colors.green, size: 46),
                const SizedBox(height: 10),
                const Text(
                  "Tải CV lên",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  cvFileName == null
                      ? "Hỗ trợ file PDF, DOC, DOCX"
                      : "File đã chọn: $cvFileName",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cvFileName == null ? Colors.grey : Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: pickCvFile,
                  icon: const Icon(Icons.folder_open, color: Colors.white),
                  label: const Text(
                    "Tải lên",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSubmitting ? Colors.grey : Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: isSubmitting ? null : submitCv,
              child: Text(
                isSubmitting ? "ĐANG GỬI..." : "ỨNG TUYỂN NGAY",
                style: const TextStyle(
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

  Widget buildDynamicSection({
    required String title,
    required List<TextEditingController> controllers,
    required String hintText,
    required VoidCallback onAdd,
    required void Function(int index) onRemove,
    int maxLines = 1,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle, color: Colors.green),
                label: const Text(
                  "Thêm",
                  style: TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(controllers.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controllers[index],
                      maxLines: maxLines,
                      decoration: InputDecoration(
                        hintText: "$hintText ${index + 1}",
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: controllers.length == 1
                        ? null
                        : () => onRemove(index),
                    icon: Icon(
                      Icons.delete_outline,
                      color: controllers.length == 1
                          ? Colors.grey
                          : Colors.redAccent,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green),
        labelText: label,
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
