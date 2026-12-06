import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:do_an_mobile/UngVien/utils/api_constants.dart';

class DoiMatKhau extends StatefulWidget {
  const DoiMatKhau({super.key});

  @override
  State<DoiMatKhau> createState() => _DoiMatKhauState();
}

class _DoiMatKhauState extends State<DoiMatKhau> {
  final TextEditingController _oldPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController =
      TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _showOldPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  static const Color primaryGreen = Color(0xFF16A34A);

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String password) {
    if (password.trim().isEmpty) {
      return "Vui lòng nhập mật khẩu mới";
    }

    if (password.length < 8 || password.length > 32) {
      return "Mật khẩu phải từ 8 đến 32 ký tự";
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(password)) {
      return "Mật khẩu phải có ít nhất 1 chữ cái";
    }

    if (!RegExp(r'\d').hasMatch(password)) {
      return "Mật khẩu phải có ít nhất 1 chữ số";
    }

    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return "Mật khẩu phải có ít nhất 1 ký tự đặc biệt";
    }

    return null;
  }

  String _extractMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();

        if (message != null && message.trim().isNotEmpty) {
          return message;
        }
      }

      if (decoded is String && decoded.trim().isNotEmpty) {
        return decoded;
      }
    } catch (_) {
      if (response.body.trim().isNotEmpty) {
        return response.body;
      }
    }

    return "Đổi mật khẩu thất bại";
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryGreen,
      ),
    );
  }

  Future<void> _changePassword() async {
    final oldPassword = _oldPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (oldPassword.isEmpty) {
      _showSnack("Vui lòng nhập mật khẩu cũ", isError: true);
      return;
    }

    final passwordError = _validatePassword(newPassword);
    if (passwordError != null) {
      _showSnack(passwordError, isError: true);
      return;
    }

    if (newPassword != confirmPassword) {
      _showSnack("Xác nhận mật khẩu mới không khớp", isError: true);
      return;
    }

    if (oldPassword == newPassword) {
      _showSnack(
        "Mật khẩu mới không được trùng mật khẩu cũ",
        isError: true,
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final int userId = prefs.getInt('userId') ?? 0;

    if (userId == 0) {
      _showSnack(
        "Không tìm thấy tài khoản. Vui lòng đăng nhập lại",
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.put(
        Uri.parse(ApiConstants.changePassword(userId)),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "oldPassword": oldPassword,
          "newPassword": newPassword,
        }),
      );

      debugPrint("CHANGE PASSWORD STATUS: ${response.statusCode}");
      debugPrint("CHANGE PASSWORD BODY: ${response.body}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        _showSnack("Đổi mật khẩu thành công");
        Navigator.pop(context);
      } else {
        _showSnack(_extractMessage(response), isError: true);
      }
    } catch (e) {
      debugPrint("Lỗi đổi mật khẩu: $e");

      if (!mounted) return;

      _showSnack("Không kết nối được server", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _passwordInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryGreen),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        title: const Text("Đổi mật khẩu"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: primaryGreen.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        size: 42,
                        color: primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Cập nhật mật khẩu",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Nhập mật khẩu cũ và mật khẩu mới để bảo vệ tài khoản của bạn",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 26),

                    _passwordInput(
                      controller: _oldPasswordController,
                      label: "Mật khẩu cũ",
                      icon: Icons.lock_outline,
                      obscureText: !_showOldPassword,
                      onToggle: () {
                        setState(() {
                          _showOldPassword = !_showOldPassword;
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    _passwordInput(
                      controller: _newPasswordController,
                      label: "Mật khẩu mới",
                      icon: Icons.lock_reset_outlined,
                      obscureText: !_showNewPassword,
                      onToggle: () {
                        setState(() {
                          _showNewPassword = !_showNewPassword;
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    _passwordInput(
                      controller: _confirmPasswordController,
                      label: "Xác nhận mật khẩu mới",
                      icon: Icons.verified_user_outlined,
                      obscureText: !_showConfirmPassword,
                      onToggle: () {
                        setState(() {
                          _showConfirmPassword = !_showConfirmPassword;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Mật khẩu mới phải có 8-32 ký tự, gồm chữ cái, số và ký tự đặc biệt.",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _changePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          disabledBackgroundColor:
                              primaryGreen.withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Đổi mật khẩu",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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