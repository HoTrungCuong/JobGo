import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../UngVien/utils/api_constants.dart';

class CapNhatThongTinNtdPage extends StatefulWidget {
  const CapNhatThongTinNtdPage({super.key});

  @override
  State<CapNhatThongTinNtdPage> createState() => _CapNhatThongTinNtdPageState();
}

class _CapNhatThongTinNtdPageState extends State<CapNhatThongTinNtdPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _linhVucCtrl = TextEditingController();
  final TextEditingController _websiteCtrl = TextEditingController();
  final TextEditingController _moTaCtrl = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isUploadingLogo = false;

  int userId = 0;
  String logo = '';

  @override
  void initState() {
    super.initState();
    _loadDataFromApi();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _linhVucCtrl.dispose();
    _websiteCtrl.dispose();
    _moTaCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDataFromApi() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      if (userId == 0) {
        throw Exception('Không tìm thấy userId');
      }

      final url = '${ApiConstants.nhaTuyenDung}/by-taikhoan/$userId';

      debugPrint('LOAD NTD UPDATE URL: $url');

      final response = await http.get(Uri.parse(url));

      debugPrint('LOAD NTD UPDATE STATUS: ${response.statusCode}');
      debugPrint('LOAD NTD UPDATE BODY: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Status: ${response.statusCode} | Body: ${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      _nameCtrl.text = data['tenCongTy']?.toString() ?? '';
      _phoneCtrl.text = data['soDienThoai']?.toString() ?? '';
      _addressCtrl.text = data['diaChi']?.toString() ?? '';
      _linhVucCtrl.text = data['linhVuc']?.toString() ?? '';
      _websiteCtrl.text = data['website']?.toString() ?? '';
      _moTaCtrl.text = data['moTa']?.toString() ?? '';
      logo = data['logo']?.toString() ?? '';

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('LỖI LOAD NTD UPDATE: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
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

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  String _normalizePhone(String value) {
    return value.replaceAll(RegExp(r'[\s.-]'), '');
  }

  String _normalizeWebsite(String value) {
    final raw = value.trim();
    if (raw.isEmpty ||
        raw.startsWith('http://') ||
        raw.startsWith('https://')) {
      return raw;
    }

    return 'https://$raw';
  }

  String? _validateCompanyInput({
    required String tenCongTy,
    required String soDienThoai,
    required String diaChi,
    required String linhVuc,
    required String website,
    required String moTa,
  }) {
    if (tenCongTy.isEmpty) return 'Tên công ty không được để trống';
    if (tenCongTy.length < 2 || tenCongTy.length > 150) {
      return 'Tên công ty phải từ 2 đến 150 ký tự';
    }

    final validCompanyName = RegExp(
      r"^[a-zA-ZÀ-ỹ0-9\s'.,&()/-]+$",
    ).hasMatch(tenCongTy);
    if (!validCompanyName) return 'Tên công ty chứa ký tự không hợp lệ';

    final normalizedPhone = _normalizePhone(soDienThoai);
    if (normalizedPhone.isNotEmpty) {
      final validPhone = RegExp(
        r'^(0\d{9}|\+84\d{9})$',
      ).hasMatch(normalizedPhone);
      if (!validPhone) {
        return 'Số điện thoại phải có dạng 0xxxxxxxxx hoặc +84xxxxxxxxx';
      }
    }

    if (diaChi.length > 255) return 'Địa chỉ không được vượt quá 255 ký tự';
    if (linhVuc.length > 100) {
      return 'Lĩnh vực hoạt động không được vượt quá 100 ký tự';
    }

    final normalizedWebsite = _normalizeWebsite(website);
    if (normalizedWebsite.length > 255) {
      return 'Website không được vượt quá 255 ký tự';
    }

    if (normalizedWebsite.isNotEmpty) {
      final uri = Uri.tryParse(normalizedWebsite);
      final validWebsite =
          uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.host.contains('.');
      if (!validWebsite) return 'Website không hợp lệ';
    }

    if (moTa.length > 1000) {
      return 'Mô tả công ty không được vượt quá 1000 ký tự';
    }

    return null;
  }

  String _extractApiError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        if (message != null && message.trim().isNotEmpty) {
          return message;
        }
      }
    } catch (_) {}

    return response.body.trim().isEmpty
        ? 'Thao tác thất bại'
        : response.body.trim();
  }

  String _cleanException(Object error) {
    return error.toString().replaceFirst('Exception: ', '').trim();
  }

  Future<void> _pickAndUploadLogo() async {
    if (_isUploadingLogo) return;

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
        _isUploadingLogo = true;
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
        _isUploadingLogo = false;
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
        _isUploadingLogo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi cập nhật logo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveDataToApi() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    final tenCongTy = _nameCtrl.text.trim();
    final soDienThoai = _phoneCtrl.text.trim();
    final diaChi = _addressCtrl.text.trim();
    final linhVuc = _linhVucCtrl.text.trim();
    final website = _websiteCtrl.text.trim();
    final moTa = _moTaCtrl.text.trim();

    final validationError = _validateCompanyInput(
      tenCongTy: tenCongTy,
      soDienThoai: soDienThoai,
      diaChi: diaChi,
      linhVuc: linhVuc,
      website: website,
      moTa: moTa,
    );

    if (validationError != null) {
      _showSnack(validationError, isError: true);
      return;
    }

    final normalizedPhone = _normalizePhone(soDienThoai);
    final normalizedWebsite = _normalizeWebsite(website);

    setState(() {
      _isSaving = true;
    });

    try {
      if (userId == 0) {
        throw Exception('Không tìm thấy userId');
      }

      final url = '${ApiConstants.nhaTuyenDung}/update-by-taikhoan/$userId';

      final body = {
        'tenCongTy': tenCongTy,
        'soDienThoai': normalizedPhone,
        'diaChi': diaChi,
        'linhVuc': linhVuc,
        'website': normalizedWebsite,
        'moTa': moTa,
        'logo': logo,
      };

      debugPrint('UPDATE NTD URL: $url');
      debugPrint('UPDATE NTD BODY: ${jsonEncode(body)}');

      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      debugPrint('UPDATE NTD STATUS: ${response.statusCode}');
      debugPrint('UPDATE NTD BODY RESPONSE: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(_extractApiError(response));
      }

      final data = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'ntd_company_name',
        data['tenCongTy']?.toString() ?? tenCongTy,
      );
      await prefs.setString(
        'ntd_company_phone',
        data['soDienThoai']?.toString() ?? normalizedPhone,
      );
      await prefs.setString(
        'ntd_company_address',
        data['diaChi']?.toString() ?? diaChi,
      );
      await prefs.setString(
        'ntd_company_field',
        data['linhVuc']?.toString() ?? linhVuc,
      );
      await prefs.setString(
        'ntd_company_website',
        data['website']?.toString() ?? normalizedWebsite,
      );
      await prefs.setString(
        'ntd_company_description',
        data['moTa']?.toString() ?? moTa,
      );
      await prefs.setString(
        'ntd_company_logo',
        data['logo']?.toString() ?? logo,
      );

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lưu thông tin công ty thành công'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('LỖI UPDATE NTD: $e');

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi lưu thông tin công ty: ${_cleanException(e)}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  InputDecoration _decor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoImage = _logoProvider();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Cập nhật thông tin công ty',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00C853), Color(0xFF009688)],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isUploadingLogo ? null : _pickAndUploadLogo,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.white,
                          backgroundImage: logoImage,
                          child: logoImage == null
                              ? const Icon(
                                  Icons.business,
                                  size: 45,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: _isUploadingLogo
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 18,
                                ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Bấm vào logo để thay đổi ảnh công ty',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  TextField(
                    controller: _nameCtrl,
                    decoration: _decor('Tên công ty'),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _phoneCtrl,
                    decoration: _decor('Số điện thoại'),
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _addressCtrl,
                    decoration: _decor('Địa chỉ'),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _linhVucCtrl,
                    decoration: _decor('Lĩnh vực hoạt động'),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _websiteCtrl,
                    decoration: _decor('Website'),
                    keyboardType: TextInputType.url,
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _moTaCtrl,
                    decoration: _decor('Mô tả công ty'),
                    minLines: 3,
                    maxLines: 5,
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _isSaving || _isUploadingLogo
                          ? null
                          : _saveDataToApi,
                      child: Text(
                        _isSaving ? 'ĐANG LƯU...' : 'LƯU THAY ĐỔI',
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
}
