import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ung_vien_profile_model.dart';
import '../utils/api_constants.dart';

class UngVienProfileService {
  Future<UngVienProfileModel> loadLocalProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = prefs.getInt('userId') ?? 0;
    final cachedName = prefs.getString('userName') ?? 'Người dùng';
    final cachedEmail = prefs.getString('userEmail') ?? '';
    final cachedAvatar = prefs.getString('avatarPath') ?? '';
    final cachedPhone = prefs.getString('userPhone') ?? '';
    final cachedAddress = prefs.getString('userAddress') ?? '';
    final cachedGender = prefs.getString('userGender') ?? '';
    final cachedBirthDate = prefs.getString('userBirthDate') ?? '';

    return UngVienProfileModel(
      userId: userId,
      userName: cachedName,
      userEmail: cachedEmail,
      userCode: userId == 0 ? '...' : userId.toString(),
      userPhone: cachedPhone,
      userAddress: cachedAddress,
      userGender: cachedGender,
      userBirthDate: cachedBirthDate,
      avatarPath: cachedAvatar,
    );
  }

  Future<UngVienProfileModel?> fetchRemoteAccount(
    UngVienProfileModel current,
  ) async {
    if (current.userId == 0) return null;

    final response = await http.get(
      Uri.parse('${ApiConstants.ungVien}/by-taikhoan/${current.userId}'),
    );

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);

    final profile = UngVienProfileModel.fromJson(data);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('userName', profile.userName);
    await prefs.setString('userEmail', profile.userEmail);
    await prefs.setString('avatarPath', profile.avatarPath);
    await prefs.setString('userPhone', profile.userPhone);
    await prefs.setString('userAddress', profile.userAddress);
    await prefs.setString('userGender', profile.userGender);
    await prefs.setString('userBirthDate', profile.userBirthDate);

    return profile;
  }

  Future<void> saveAvatarPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('avatarPath', path);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> updateProfile({
    required int userId,
    required String hoTen,
    required String soDienThoai,
    required String gioiTinh,
    required String ngaySinh,
    required String diaChi,
    required String anhDaiDien,
  }) async {
    final body = {
      'idTaikhoan': userId,
      'hoTen': hoTen,
      'soDienThoai': soDienThoai,
      'gioiTinh': gioiTinh,
      'ngaySinh': ngaySinh,
      'diaChi': diaChi,
      'anhDaiDien': anhDaiDien,
    };

    final response = await http.put(
      Uri.parse('${ApiConstants.ungVien}/update-by-taikhoan/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(_extractErrorMessage(response));
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('userName', hoTen);
    await prefs.setString('userPhone', soDienThoai);
    await prefs.setString('userAddress', diaChi);
    await prefs.setString('userGender', gioiTinh);
    await prefs.setString('userBirthDate', ngaySinh);
    await prefs.setString('avatarPath', anhDaiDien);
  }

  String _extractErrorMessage(http.Response response) {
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

    return 'Cập nhật thất bại';
  }
}
