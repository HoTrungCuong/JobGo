import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:do_an_mobile/UngVien/views/ntd_uv.dart';
import 'package:do_an_mobile/UngVien/views/thongbao.dart';
import 'package:do_an_mobile/UngVien/views/taikhoan.dart';
import 'package:do_an_mobile/UngVien/views/taocv.dart';
import 'package:do_an_mobile/UngVien/views/map_page.dart';
import 'package:do_an_mobile/UngVien/views/detail.dart';
import 'package:do_an_mobile/UngVien/utils/api_constants.dart';

class TrangChu extends StatefulWidget {
  const TrangChu({super.key});

  @override
  State<TrangChu> createState() => _TrangChuState();
}

class _TrangChuState extends State<TrangChu> {
  int currentIndex = 0;

  String selectedLocation = "Tất cả";
  String searchText = "";

  bool isLoadingJobs = true;
  String errorMessage = "";

  List<Map<String, String>> jobs = [];

  @override
  void initState() {
    super.initState();
    _loadTinTuyenDungFromApi();
  }

  Future<void> _loadTinTuyenDungFromApi() async {
    setState(() {
      isLoadingJobs = true;
      errorMessage = "";
    });

    try {
      final response = await http.get(Uri.parse(ApiConstants.tinTuyenDung));

      debugPrint("TIN TUYEN DUNG STATUS: ${response.statusCode}");
      debugPrint("TIN TUYEN DUNG BODY: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Không lấy được tin tuyển dụng");
      }

      final List<dynamic> data = jsonDecode(response.body);

      final List<Map<String, String>> loadedJobs = data
          .map<Map<String, String>>((item) {
            return {
              "idTin": item["idTin"]?.toString() ?? "",
              "idNtd": item["idNtd"]?.toString() ?? "",
              "title": item["tieuDe"]?.toString() ?? "Chưa có tiêu đề",
              "company": item["tenCongTy"]?.toString() ?? "Nhà tuyển dụng",
              "logo": item["logo"]?.toString() ?? "",
              "salary": item["mucLuong"]?.toString() ?? "Thỏa thuận",
              "location": item["diaDiem"]?.toString() ?? "Chưa cập nhật",
              "experience": item["kinhNghiem"]?.toString() ?? "Không yêu cầu",
              "jobType": item["hinhThuc"]?.toString() ?? "Chưa cập nhật",
              "category": item["nganhNghe"]?.toString() ?? "Chưa cập nhật",
              "deadline": item["hanNop"]?.toString() ?? "",
              "createdAt": item["ngayDang"]?.toString() ?? "",
              "status": item["trangThai"]?.toString() ?? "",
              "description": item["moTaCongViec"]?.toString() ?? "",
              "requirement": item["yeuCau"]?.toString() ?? "",
              "benefit": item["quyenLoi"]?.toString() ?? "",
            };
          })
          .toList();

      if (!mounted) return;

      setState(() {
        jobs = loadedJobs;
        isLoadingJobs = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        jobs = [];
        isLoadingJobs = false;
        errorMessage = "Không kết nối được server hoặc API chưa đúng";
      });

      debugPrint("LỖI LOAD TIN TUYỂN DỤNG: $e");
    }
  }

  List<Map<String, String>> get filteredJobs {
    return jobs.where((job) {
      final location = job["location"] ?? "";
      final title = job["title"] ?? "";
      final company = job["company"] ?? "";
      final salary = job["salary"] ?? "";
      final category = job["category"] ?? "";

      final bool matchLocation =
          selectedLocation == "Tất cả" ||
          location.toLowerCase().contains(selectedLocation.toLowerCase());

      final bool matchSearch =
          searchText.trim().isEmpty ||
          title.toLowerCase().contains(searchText.toLowerCase()) ||
          company.toLowerCase().contains(searchText.toLowerCase()) ||
          location.toLowerCase().contains(searchText.toLowerCase()) ||
          salary.toLowerCase().contains(searchText.toLowerCase()) ||
          category.toLowerCase().contains(searchText.toLowerCase());

      return matchLocation && matchSearch;
    }).toList();
  }

  String _formatDate(String value) {
    if (value.trim().isEmpty) return "";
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

  Widget _buildCompanyLogo(String logo) {
    final imageUrl = _buildImageUrl(logo);

    if (imageUrl.isEmpty) {
      return Container(
        height: 60,
        width: 60,
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.business, color: Colors.green, size: 34),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl,
        height: 60,
        width: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.business, color: Colors.green, size: 34),
          );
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
              top: 40,
              left: 15,
              right: 15,
              bottom: 15,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Tìm kiếm việc làm, công ty, địa điểm",
                    prefixIcon: const Icon(Icons.search, color: Colors.green),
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
            child: RefreshIndicator(
              color: Colors.green,
              onRefresh: _loadTinTuyenDungFromApi,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 15),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.green,
                            elevation: 0,
                            side: const BorderSide(color: Colors.green),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.all(15),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MapPage(jobs: jobs),
                              ),
                            );
                          },
                          icon: const Icon(Icons.map),
                          label: const Text(
                            "Khám phá việc làm gần bạn",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green),
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE8F5E9), Colors.white],
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.person, size: 40, color: Colors.green),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "> 20.000 Nhà tuyển dụng đang tìm kiếm ứng viên\nTạo CV ngay để NTD tìm thấy bạn!",
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const TaoCV(),
                                  ),
                                );
                              },
                              child: const Text(
                                "Tạo CV",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(
                        children: [
                          const Text(
                            "Việc làm tốt nhất",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "${filteredJobs.length} tin",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        filterItem("Tất cả"),
                        filterItem("Hà Nội"),
                        filterItem("Hồ Chí Minh"),
                      ],
                    ),

                    const SizedBox(height: 10),

                    if (isLoadingJobs)
                      const Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: CircularProgressIndicator(color: Colors.green),
                      )
                    else if (errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.wifi_off,
                              size: 70,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadTinTuyenDungFromApi,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: const Text(
                                "Tải lại",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (filteredJobs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text(
                          "Không có tin tuyển dụng phù hợp",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      Column(
                        children: filteredJobs.map((job) {
                          return jobItem(job);
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TaoCV()),
            );
          }
          if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NTD_UV()),
            );
          }
          if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ThongBao()),
            );
          }
          if (index == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TaiKhoan()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: "Tạo CV",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "NTD -> UV"),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Thông báo",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tài khoản"),
        ],
      ),
    );
  }

  Widget filterItem(String title) {
    final bool isSelected = selectedLocation == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLocation = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(color: isSelected ? Colors.white : Colors.black),
        ),
      ),
    );
  }

  Widget jobItem(Map<String, String> job) {
    final title = job["title"] ?? "";
    final company = job["company"] ?? "";
    final logo = job["logo"] ?? "";
    final salary = job["salary"] ?? "";
    final location = job["location"] ?? "";
    final experience = job["experience"] ?? "";
    final jobType = job["jobType"] ?? "";
    final category = job["category"] ?? "";
    final deadline = _formatDate(job["deadline"] ?? "");

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobDetailPage(
              idTin: job["idTin"] ?? "",
              idNtd: job["idNtd"] ?? "",
              title: title,
              company: company,
              logo: logo,
              salary: salary,
              location: location,
              experience: experience,
              jobType: jobType,
              category: category,
              deadline: job["deadline"] ?? "",
              createdAt: job["createdAt"] ?? "",
              status: job["status"] ?? "",
              description: job["description"] ?? "",
              requirement: job["requirement"] ?? "",
              benefit: job["benefit"] ?? "",
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.green),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            _buildCompanyLogo(logo),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(company),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      chip(salary),
                      chip(location),
                      if (experience.trim().isNotEmpty) chip(experience),
                      if (jobType.trim().isNotEmpty) chip(jobType),
                      if (deadline.trim().isNotEmpty) chip("Hạn: $deadline"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text),
    );
  }
}
