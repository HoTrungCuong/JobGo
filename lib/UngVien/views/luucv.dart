import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:do_an_mobile/UngVien/controllers/cv_controller.dart';
import 'package:do_an_mobile/UngVien/models/ho_so_cv_model.dart';
import 'package:do_an_mobile/UngVien/utils/api_constants.dart';
import 'package:do_an_mobile/UngVien/utils/cv_pdf_helper.dart';
import 'package:do_an_mobile/UngVien/views/detail.dart';
import 'package:do_an_mobile/UngVien/views/trangchu.dart';
import 'package:do_an_mobile/UngVien/views/taomau.dart';

class LuuCvPage extends StatefulWidget {
  final bool showDownloadButton;
  final bool showEditButton;

  final String? idCv;
  final String type;

  const LuuCvPage({
    super.key,
    this.showDownloadButton = true,
    this.showEditButton = true,
    this.idCv,
    this.type = "simple",
  });

  @override
  State<LuuCvPage> createState() => _LuuCvPageState();
}

class _LuuCvPageState extends State<LuuCvPage> {
  bool allowSearch = false;
  bool isLoadingCv = true;

  bool isLoadingSuggestedJobs = true;
  String suggestedJobsError = "";
  List<Map<String, String>> suggestedJobs = [];

  final CvController _cvController = CvController();
  HoSoCvModel? cvData;

  @override
  void initState() {
    super.initState();

    if (widget.idCv != null && widget.idCv!.trim().isNotEmpty) {
      fetchCvById(widget.idCv!);
    } else {
      fetchCvFromDatabase();
    }

    fetchLatestSuggestedJobs();
  }

  String getValue(List<String> keys, {String defaultValue = ""}) {
    return cvData?.getValue(keys, defaultValue: defaultValue) ?? defaultValue;
  }

  Map<String, dynamic> parseJsonField(String value) {
    if (value.trim().isEmpty) return {};

    try {
      final decoded = jsonDecode(value);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      return {};
    }
  }

  String formatMapData(Map<String, dynamic> data) {
    if (data.isEmpty) return "Chưa cập nhật";

    final result = data.entries
        .where((e) => e.value != null && e.value.toString().trim().isNotEmpty)
        .map((e) => "${e.key}: ${e.value}")
        .join("\n");

    return result.isEmpty ? "Chưa cập nhật" : result;
  }

  String removeVietnameseAccent(String text) {
    const vietnamese =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';

    const latin =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';

    String result = text;

    for (int i = 0; i < vietnamese.length; i++) {
      result = result.replaceAll(vietnamese[i], latin[i]);
    }

    return result;
  }

  String pdfText(String text) {
    return removeVietnameseAccent(text);
  }

  Future<void> fetchCvFromDatabase() async {
    try {
      final latestCv = await _cvController.getLatestCv();

      if (!mounted) return;

      setState(() {
        cvData = latestCv;
        allowSearch = latestCv
                .getValue(
                  ["trangThaiTimViec", "trang_thai_tim_viec"],
                  defaultValue: "true",
                )
                .toLowerCase() !=
            "false";
        isLoadingCv = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCv = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi lấy dữ liệu CV: $e")),
      );
    }
  }

  Future<void> fetchCvById(String idCv) async {
    try {
      final cv = await _cvController.getCvById(idCv);

      if (!mounted) return;

      setState(() {
        cvData = cv;
        allowSearch = cv
                .getValue(
                  ["trangThaiTimViec", "trang_thai_tim_viec"],
                  defaultValue: "true",
                )
                .toLowerCase() !=
            "false";
        isLoadingCv = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCv = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi lấy dữ liệu CV: $e")),
      );
    }
  }

  Future<void> fetchLatestSuggestedJobs() async {
    setState(() {
      isLoadingSuggestedJobs = true;
      suggestedJobsError = "";
    });

    try {
      final response = await http.get(Uri.parse(ApiConstants.tinTuyenDung));

      debugPrint("LUU CV - TIN TUYEN DUNG STATUS: ${response.statusCode}");
      debugPrint("LUU CV - TIN TUYEN DUNG BODY: ${response.body}");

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

      loadedJobs.sort((a, b) {
        final dateA = DateTime.tryParse(a["createdAt"] ?? "");
        final dateB = DateTime.tryParse(b["createdAt"] ?? "");

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA);
      });

      if (!mounted) return;

      setState(() {
        suggestedJobs = loadedJobs.take(2).toList();
        isLoadingSuggestedJobs = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        suggestedJobs = [];
        suggestedJobsError = "Không tải được việc làm phù hợp";
        isLoadingSuggestedJobs = false;
      });

      debugPrint("LỖI LOAD VIỆC LÀM PHÙ HỢP: $e");
    }
  }

  Future<void> updateSearchStatus(bool value) async {
    setState(() {
      allowSearch = value;
    });

    try {
      final idCv = widget.idCv ?? getValue(["idCv", "id_cv"]);

      if (idCv.trim().isEmpty) {
        throw Exception("Không tìm thấy id CV");
      }

      await _cvController.updateSearchStatus(
        idCv: idCv,
        value: value,
      );
    } catch (_) {}
  }

  Future<void> downloadCvPdf() async {
    if (cvData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Chưa có dữ liệu CV để tải")),
      );
      return;
    }

    await CvPdfHelper.sharePdf(cvData!);
  }

  void goToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const TrangChu(),
      ),
      (route) => false,
    );
  }

  void goToEditCv() {
    final currentIdCv = widget.idCv ?? getValue(["idCv", "id_cv"]);

    final currentType = widget.type.trim().isNotEmpty
        ? widget.type
        : getValue(
            ["loaiMauCv", "loai_mau_cv"],
            defaultValue: "simple",
          );

    if (currentIdCv.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Không tìm thấy CV để chỉnh sửa"),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaoMau(
          type: currentType,
          isEdit: true,
          idCv: currentIdCv,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tieuDeCv = getValue(
      ["tieuDeCv", "tieu_de_cv"],
      defaultValue: "CV của tôi",
    );

    final hoTen = getValue(
      ["hoTen", "ho_ten"],
      defaultValue: "Ứng viên",
    );

    final currentType = widget.type.trim().isNotEmpty
        ? widget.type
        : getValue(
            ["loaiMauCv", "loai_mau_cv"],
            defaultValue: "simple",
          );

    return Scaffold(
      backgroundColor: const Color(0xfff4f5f8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leadingWidth: 110,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Row(
            children: [
              SizedBox(width: 16),
              Icon(
                Icons.close,
                color: Color(0xff243447),
                size: 30,
              ),
              SizedBox(width: 8),
              Text(
                "Đóng",
                style: TextStyle(
                  color: Color(0xff243447),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
      body: isLoadingCv
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xff00b14f),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 28),
                    child: Column(
                      children: [
                        const Text(
                          "Lưu CV thành công!",
                          style: TextStyle(
                            color: Color(0xff00b14f),
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "Hồ sơ của bạn đã được cập nhật.\nBạn có thể dùng CV này để ứng tuyển ngay.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xff243447),
                            fontSize: 22,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 36),
                        _buildCvCard(
                          tieuDeCv: tieuDeCv,
                          hoTen: hoTen,
                          type: currentType,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSearchPermissionSection(),
                  const SizedBox(height: 10),
                  _buildSuggestedJobsSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildCvCard({
    required String tieuDeCv,
    required String hoTen,
    required String type,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildCvThumbnail(
            hoTen: hoTen,
            type: type,
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tieuDeCv,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xff243447),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: type == "pro"
                        ? Colors.green.shade50
                        : Colors.pink.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: type == "pro"
                          ? Colors.green.shade200
                          : Colors.pink.shade200,
                    ),
                  ),
                  child: Text(
                    type == "pro" ? "Mẫu Simple" : "Mẫu Pro",
                    style: TextStyle(
                      color: type == "pro"
                          ? Colors.green.shade700
                          : Colors.pink.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 52),
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCvThumbnail({
    required String hoTen,
    required String type,
  }) {
    if (type == "pro") {
      return Container(
        width: 86,
        height: 130,
        color: const Color(0xfff5dce5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 40,
                color: Colors.pink.shade200,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hoTen,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xff5d4037),
                fontSize: 7,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 60,
              height: 4,
              color: Colors.pink.shade100,
            ),
            const SizedBox(height: 5),
            Container(
              width: 50,
              height: 4,
              color: Colors.pink.shade100,
            ),
          ],
        ),
      );
    }

    return Container(
      width: 86,
      height: 130,
      color: const Color(0xff4a2f33),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.grey.shade300,
            child: const Icon(
              Icons.person,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hoTen,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 7,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 60,
            height: 4,
            color: Colors.white.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 5),
          Container(
            width: 50,
            height: 4,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.showEditButton)
          OutlinedButton.icon(
            onPressed: goToEditCv,
            icon: const Icon(
              Icons.edit,
              color: Color(0xff00b14f),
            ),
            label: const Text(
              'Sửa lại',
              style: TextStyle(
                color: Color(0xff00b14f),
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: Color(0xff00b14f),
                width: 1.4,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: goToHome,
          icon: const Icon(
            Icons.home,
            color: Color(0xff00b14f),
          ),
          label: const Text(
            'Home',
            style: TextStyle(
              color: Color(0xff00b14f),
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(
              color: Color(0xff00b14f),
              width: 1.4,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),
          ),
        ),
        if (widget.showDownloadButton)
          OutlinedButton(
            onPressed: downloadCvPdf,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff00b14f),
              side: const BorderSide(
                color: Color(0xff00b14f),
                width: 1.5,
              ),
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(14),
            ),
            child: const Icon(Icons.download),
          ),
      ],
    );
  }

  Widget _buildSearchPermissionSection() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Cho phép NTD tìm kiếm hồ sơ",
                  style: TextStyle(
                    color: Color(0xff243447),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Switch(
                value: allowSearch,
                activeThumbColor: const Color(0xff00b14f),
                onChanged: updateSearchStatus,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Bật Cho phép ngay để không bỏ lỡ những cơ hội\nnghề nghiệp đầy tiềm năng.",
            style: TextStyle(
              color: Color(0xff243447),
              fontSize: 20,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Icon(
                Icons.help_outline,
                color: Color(0xff00b14f),
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                "Tìm hiểu thêm",
                style: TextStyle(
                  color: Color(0xff00b14f),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedJobsSection() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Việc làm phù hợp với CV của bạn",
            style: TextStyle(
              color: Color(0xff243447),
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          if (isLoadingSuggestedJobs)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(
                  color: Color(0xff00b14f),
                ),
              ),
            )
          else if (suggestedJobsError.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                suggestedJobsError,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 16,
                ),
              ),
            )
          else if (suggestedJobs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                "Chưa có tin tuyển dụng phù hợp",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 16,
                ),
              ),
            )
          else
            ...suggestedJobs.map((job) {
              return _buildJobCard(job);
            }),
        ],
      ),
    );
  }

  Widget _buildJobCard(Map<String, String> job) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobDetailPage(
              idTin: job["idTin"] ?? "",
              idNtd: job["idNtd"] ?? "",
              title: job["title"] ?? "",
              company: job["company"] ?? "",
              logo: job["logo"] ?? "",
              salary: job["salary"] ?? "",
              location: job["location"] ?? "",
              experience: job["experience"] ?? "",
              jobType: job["jobType"] ?? "",
              category: job["category"] ?? "",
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
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xfff0fff6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xff00b14f),
            width: 1.3,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Icon(
                  Icons.business,
                  color: Color(0xff00b14f),
                  size: 42,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job["title"] ?? "",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xff243447),
                      fontSize: 20,
                      height: 1.25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    job["company"] ?? "Nhà tuyển dụng",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: const Color(0xff00b14f),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.attach_money,
                              color: Color(0xff00b14f),
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              job["salary"] ?? "Thỏa thuận",
                              style: const TextStyle(
                                color: Color(0xff00b14f),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Text(
                            job["location"] ?? "Chưa cập nhật",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xff243447),
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xff00b14f),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.favorite_border,
                color: Color(0xff00b14f),
              ),
            ),
          ],
        ),
      ),
    );
  }
}