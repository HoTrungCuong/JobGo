class UngVienProfileModel {
  final int userId;
  final String userName;
  final String userEmail;
  final String userCode;
  final String userPhone;
  final String userAddress;
  final String userGender;
  final String userBirthDate;
  final String avatarPath;

  UngVienProfileModel({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userCode,
    this.userPhone = '',
    this.userAddress = '',
    this.userGender = '',
    this.userBirthDate = '',
    this.avatarPath = '',
  });

  factory UngVienProfileModel.fromJson(Map<String, dynamic> json) {
    final ungVien = json['ungVien'] ?? json['UngVien'];

    String safeDate(dynamic value) {
      if (value == null) return '';
      final text = value.toString();
      if (text.length >= 10) {
        return text.substring(0, 10);
      }
      return text;
    }

    return UngVienProfileModel(
      userId:
          json['idTaikhoan'] ??
          json['IdTaikhoan'] ??
          json['idTaiKhoan'] ??
          json['IdTaiKhoan'] ??
          0,

      userName:
          json['hoTen'] ??
          json['HoTen'] ??
          ungVien?['hoTen'] ??
          ungVien?['HoTen'] ??
          'Người dùng',

      userEmail: json['email'] ?? json['Email'] ?? '',

      userCode:
          (json['idTaikhoan'] ??
                  json['IdTaikhoan'] ??
                  json['idTaiKhoan'] ??
                  json['IdTaiKhoan'] ??
                  0)
              .toString(),

      userPhone: json['soDienThoai'] ?? json['SoDienThoai'] ?? '',

      userAddress:
          json['diaChi'] ??
          json['DiaChi'] ??
          ungVien?['diaChi'] ??
          ungVien?['DiaChi'] ??
          '',

      userGender:
          json['gioiTinh'] ??
          json['GioiTinh'] ??
          ungVien?['gioiTinh'] ??
          ungVien?['GioiTinh'] ??
          '',

      userBirthDate: safeDate(
        json['ngaySinh'] ??
            json['NgaySinh'] ??
            ungVien?['ngaySinh'] ??
            ungVien?['NgaySinh'],
      ),

      avatarPath:
          json['anhDaiDien'] ??
          json['AnhDaiDien'] ??
          ungVien?['anhDaiDien'] ??
          ungVien?['AnhDaiDien'] ??
          '',
    );
  }

  UngVienProfileModel copyWith({
    int? userId,
    String? userName,
    String? userEmail,
    String? userCode,
    String? userPhone,
    String? userAddress,
    String? userGender,
    String? userBirthDate,
    String? avatarPath,
  }) {
    return UngVienProfileModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userCode: userCode ?? this.userCode,
      userPhone: userPhone ?? this.userPhone,
      userAddress: userAddress ?? this.userAddress,
      userGender: userGender ?? this.userGender,
      userBirthDate: userBirthDate ?? this.userBirthDate,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
