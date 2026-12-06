import '../models/admin_user_model.dart';
import '../services/admin_service.dart';

class AdminController {
  final AdminService _adminService = AdminService();

  // Hàm lấy danh sách người dùng từ Service
  Future<List<AdminUserModel>> getUserList() {
    return _adminService.fetchUsers();
  }

  // Hàm gọi xử lý khóa/mở khóa tài khoản
  Future<bool> toggleUserStatus(int idTaiKhoan) {
    return _adminService.toggleUserStatus(idTaiKhoan);
  }

  Future<bool> updateUser(
    int idTaiKhoan, {
    required String hoTen,
    required String viTriUngTuyen,
    required String soDienThoai,
    required String diaChi,
  }) {
    return _adminService.updateUser(
      idTaiKhoan,
      hoTen: hoTen,
      viTriUngTuyen: viTriUngTuyen,
      soDienThoai: soDienThoai,
      diaChi: diaChi,
    );
  }

  Future<bool> deleteUser(int idTaiKhoan) {
    return _adminService.deleteUser(idTaiKhoan);
  }
}
