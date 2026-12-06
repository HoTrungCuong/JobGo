import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../UngVien/views/login.dart';
import '../../UngVien/utils/api_constants.dart';
import 'capnhat_thongtin_ntd_page.dart';

class TaiKhoanNtdPage extends StatefulWidget {
  const TaiKhoanNtdPage({super.key});

  @override
  State<TaiKhoanNtdPage> createState() => _TaiKhoanNtdPageState();
}

class _TaiKhoanNtdPageState extends State<TaiKhoanNtdPage> {
  bool trangThaiTuyenDung = true;
  bool nhanTinNhanTrucTiep = false;

  bool isLoading = true;
  bool isUploadingLogo = false;

  int userId = 0;

  String tenCongTy = 'Nhà tuyển dụng';
  String email = '';
  String soDienThoai = '';
  String logo = '';
  String diaChi = '';
  String moTa = '';
  String linhVuc = '';
  String website = '';

  @override
  void initState() {
    super.initState();
    _loadCompanyData();
  }

  Future<void> _loadCompanyData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      userId = prefs.getInt('userId') ?? 0;

      debugPrint('==============================');
      debugPrint('USER ID NTD: $userId');
      debugPrint(
        'API NTD URL: ${ApiConstants.nhaTuyenDung}/by-taikhoan/$userId',
      );
      debugPrint('==============================');

      if (userId == 0) {
        throw Exception('Không tìm thấy userId trong SharedPreferences');
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.nhaTuyenDung}/by-taikhoan/$userId'),
      );

      debugPrint('NTD PROFILE STATUS: ${response.statusCode}');
      debugPrint('NTD PROFILE BODY: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Status: ${response.statusCode} | Body: ${response.body} | userId: $userId',
        );
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        tenCongTy = data['tenCongTy']?.toString() ?? 'Nhà tuyển dụng';
        email = data['email']?.toString() ?? '';
        soDienThoai = data['soDienThoai']?.toString() ?? '';
        logo = data['logo']?.toString() ?? '';
        diaChi = data['diaChi']?.toString() ?? '';
        moTa = data['moTa']?.toString() ?? '';
        linhVuc = data['linhVuc']?.toString() ?? '';
        website = data['website']?.toString() ?? '';
        isLoading = false;
      });

      await prefs.setString('ntd_company_name', tenCongTy);
      await prefs.setString('ntd_company_logo', logo);
      await prefs.setString('ntd_company_address', diaChi);
      await prefs.setString('ntd_company_field', linhVuc);
      await prefs.setString('ntd_company_website', website);
      await prefs.setString('ntd_company_description', moTa);
      await prefs.setString('ntd_company_phone', soDienThoai);
    } catch (e) {
      debugPrint('LỖI LOAD NTD PROFILE: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không tải được thông tin công ty: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _buildImageUrl(String path) {
    if (path.trim().isEmpty) return '';

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final serverUrl = ApiConstants.baseUrl.replaceAll('/api', '');

    if (path.startsWith('/')) {
      return '$serverUrl$path';
    }

    return '$serverUrl/$path';
  }

  ImageProvider? _logoProvider() {
    final imageUrl = _buildImageUrl(logo);

    if (imageUrl.isEmpty) return null;

    return NetworkImage(imageUrl);
  }

  Future<void> _pickAndUploadLogo() async {
    if (isUploadingLogo) return;

    try {
      if (userId == 0) {
        throw Exception('Không tìm thấy userId');
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      if (file.bytes == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không đọc được ảnh đã chọn'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        isUploadingLogo = true;
      });

      final uploadUrl = '${ApiConstants.nhaTuyenDung}/upload-logo/$userId';

      debugPrint('UPLOAD LOGO URL: $uploadUrl');

      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));

      request.files.add(
        http.MultipartFile.fromBytes('file', file.bytes!, filename: file.name),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('UPLOAD LOGO STATUS: ${response.statusCode}');
      debugPrint('UPLOAD LOGO BODY: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Status: ${response.statusCode} | Body: ${response.body}',
        );
      }

      final data = jsonDecode(response.body);
      final newLogo = data['logo']?.toString() ?? '';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ntd_company_logo', newLogo);

      if (!mounted) return;

      setState(() {
        logo = newLogo;
        isUploadingLogo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật logo công ty'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint('LỖI UPLOAD LOGO: $e');

      if (!mounted) return;

      setState(() {
        isUploadingLogo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi cập nhật logo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Cập nhật Logo Công ty",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text("Chọn ảnh từ thư viện"),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadLogo();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoImage = _logoProvider();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : RefreshIndicator(
              color: Colors.green,
              onRefresh: _loadCompanyData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.only(
                        top: 60,
                        left: 15,
                        right: 15,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1B5E20),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(20),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: isUploadingLogo ? null : _showAvatarPicker,
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  CircleAvatar(
                                    radius: 35,
                                    backgroundColor: Colors.grey[200],
                                    backgroundImage: logoImage,
                                    child: logoImage == null
                                        ? const Icon(
                                            Icons.business,
                                            size: 40,
                                            color: Colors.green,
                                          )
                                        : null,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: isUploadingLogo
                                        ? const SizedBox(
                                            width: 12,
                                            height: 12,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.camera_alt,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tenCongTy,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    linhVuc.trim().isEmpty
                                        ? "Lĩnh vực: Chưa cập nhật"
                                        : "Lĩnh vực: $linhVuc",
                                    style: const TextStyle(color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    soDienThoai.trim().isEmpty
                                        ? "SĐT: Chưa cập nhật"
                                        : "SĐT: $soDienThoai",
                                    style: const TextStyle(color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        children: [
                          buildInfoCard(),

                          const SizedBox(height: 10),

                          buildItem(
                            Icons.wallet,
                            "Ví tuyển dụng: Còn 150 điểm",
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Tính năng nạp điểm đang bảo trì",
                                  ),
                                ),
                              );
                            },
                          ),

                          buildSwitch(
                            icon: Icons.campaign,
                            title: "Trạng thái tuyển dụng",
                            value: trangThaiTuyenDung,
                            onChanged: (value) {
                              setState(() {
                                trangThaiTuyenDung = value;
                              });
                            },
                            subtitle:
                                "Bật để hiển thị các tin tuyển dụng đang mở của công ty...",
                          ),

                          buildSwitch(
                            icon: Icons.chat,
                            title: "Cho phép UV nhắn tin",
                            value: nhanTinNhanTrucTiep,
                            onChanged: (value) {
                              setState(() {
                                nhanTinNhanTrucTiep = value;
                              });
                            },
                            subtitle:
                                "Cho phép ứng viên nhắn tin trực tiếp để hỏi về công việc...",
                          ),

                          const SizedBox(height: 10),

                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Quản lý công ty",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          buildItem(
                            Icons.edit_document,
                            "Cập nhật thông tin công ty",
                            onTap: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CapNhatThongTinNtdPage(),
                                ),
                              );

                              if (updated == true) {
                                _loadCompanyData();
                              }
                            },
                          ),

                          buildItem(
                            Icons.shopping_cart,
                            "Gói dịch vụ & Thanh toán",
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Chuyển đến trang Gói dịch vụ"),
                                ),
                              );
                            },
                          ),

                          buildItem(
                            Icons.lock,
                            "Đổi mật khẩu",
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Hiển thị form đổi mật khẩu"),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    title: const Text(
                                      "Xác nhận đăng xuất",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    content: const Text(
                                      "Bạn có chắc muốn đăng xuất khỏi tài khoản?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text(
                                          "Hủy",
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _logout();
                                        },
                                        child: const Text(
                                          "Đăng xuất",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Text(
                                "Đăng xuất",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget buildInfoCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Thông tin công ty",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          buildInfoLine(
            Icons.email,
            email.isEmpty ? "Email chưa cập nhật" : email,
          ),
          buildInfoLine(
            Icons.location_on,
            diaChi.isEmpty ? "Địa chỉ chưa cập nhật" : diaChi,
          ),
          buildInfoLine(
            Icons.language,
            website.isEmpty ? "Website chưa cập nhật" : website,
          ),
          buildInfoLine(
            Icons.info_outline,
            moTa.isEmpty ? "Mô tả chưa cập nhật" : moTa,
          ),
        ],
      ),
    );
  }

  Widget buildInfoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget buildItem(IconData icon, String title, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 5),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.green),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget buildSwitch({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 5),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: Colors.green,
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
