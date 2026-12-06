
import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5249/api';
    } else {
      return 'http://127.0.0.1:5249/api';
    }
  }

  static String get serverUrl => baseUrl.replaceAll('/api', '');

  static String get taiKhoan => '$baseUrl/TaiKhoan';
  static String get login => '$baseUrl/TaiKhoan/login';
  static String get hoSoCv => '$baseUrl/HoSoCV';
  static String get ungVien => '$baseUrl/UngVien';
  static String get tinTuyenDung => '$baseUrl/TinTuyenDung';
  static String get nhaTuyenDung => '$baseUrl/NhaTuyenDung';
  static String get ungTuyen => '$baseUrl/UngTuyen';
  static String get resetPassword => '$baseUrl/TaiKhoan/reset-password';
  static String get googleLogin => '$baseUrl/TaiKhoan/google-login';

  static String changePassword(int userId) =>
      '$baseUrl/TaiKhoan/change-password/$userId';
}
