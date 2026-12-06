import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/ho_so_cv_model.dart';
import 'cv_data_utils.dart';
import 'experience_utils.dart';

class CvPdfHelper {
  static Future<Uint8List> buildPdfBytes(HoSoCvModel cv) async {
    final pdf = pw.Document();

    final loaiMauCv = cv.getValue([
      'loaiMauCv',
      'loai_mau_cv',
      'type',
    ], defaultValue: 'simple');

    final tieuDeCv = cv.getValue([
      'tieuDeCv',
      'tieu_de_cv',
    ], defaultValue: 'CV');

    final avatarBase64 = cv.getValue(['anhCv', 'anh_cv'], defaultValue: '');

    Uint8List? avatarBytes;

    if (avatarBase64.trim().isNotEmpty) {
      try {
        final normalizedAvatar = avatarBase64.contains(',')
            ? avatarBase64.split(',').last
            : avatarBase64;
        avatarBytes = base64Decode(normalizedAvatar);
      } catch (_) {
        avatarBytes = null;
      }
    }

    final hoTen = cv.getValue([
      'hoTen',
      'ho_ten',
    ], defaultValue: 'Chưa cập nhật');

    final viTriUngTuyen = cv.getValue([
      'viTriUngTuyen',
      'vi_tri_ung_tuyen',
      'nganhNghe',
      'nganh_nghe',
    ], defaultValue: 'Chưa cập nhật');

    final soDienThoai = cv.getValue([
      'soDienThoai',
      'so_dien_thoai',
    ], defaultValue: 'Chưa cập nhật');

    final email = cv.getValue(['email'], defaultValue: 'Chưa cập nhật');

    final ngaySinh = cv.getValue([
      'ngaySinh',
      'ngay_sinh',
    ], defaultValue: 'Chưa cập nhật');

    final diaChi = cv.getValue([
      'diaChi',
      'dia_chi',
    ], defaultValue: 'Chưa cập nhật');

    final facebook = cv.getValue([
      'profileFacebook',
      'profile_facebook',
    ], defaultValue: 'Chưa cập nhật');

    final mucTieu = cv.getValue([
      'mucTieu',
      'muc_tieu',
    ], defaultValue: 'Chưa cập nhật');

    final hocVanRaw = cv.getValue(['hocVan', 'hoc_van']);
    final moTaHocVan = cv.getValue(['moTaHocVan', 'mo_ta_hoc_van']);
    final kinhNghiemRaw = cv.getValue(['kinhNghiem', 'kinh_nghiem']);

    final kyNang = cv.getValue([
      'kyNang',
      'ky_nang',
    ], defaultValue: 'Chưa cập nhật');

    final soThich = cv.getValue([
      'soThich',
      'so_thich',
    ], defaultValue: 'Chưa cập nhật');

    final chungChiRaw = cv.getValue(['chungChi', 'chung_chi']);
    final danhHieuRaw = cv.getValue(['danhHieu', 'danh_hieu']);
    final hoatDongRaw = cv.getValue(['hoatDong', 'hoat_dong']);

    final nguoiGioiThieu = cv.getValue([
      'nguoiGioiThieu',
      'nguoi_gioi_thieu',
    ], defaultValue: 'Chưa cập nhật');

    String decodeField(String value) {
      return value.trim().startsWith('{')
          ? CvDataUtils.formatMapData(CvDataUtils.parseJsonField(value))
          : value;
    }

    final hocVan = decodeField(hocVanRaw);
    final kinhNghiem = ExperienceUtils.toDisplayText(kinhNghiemRaw);
    final chungChi = decodeField(chungChiRaw);
    final danhHieu = decodeField(danhHieuRaw);
    final hoatDong = decodeField(hoatDongRaw);

    String pdfText(String value) => CvDataUtils.pdfText(value);

    pw.Widget avatarWidget({double size = 90}) {
      if (avatarBytes == null) {
        return pw.Container(
          width: size,
          height: size,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            border: pw.Border.all(width: 1, color: PdfColors.grey),
          ),
          child: pw.Center(
            child: pw.Text('Avatar', style: const pw.TextStyle(fontSize: 10)),
          ),
        );
      }

      return pw.Container(
        width: size,
        height: size,
        decoration: pw.BoxDecoration(
          shape: pw.BoxShape.circle,
          image: pw.DecorationImage(
            image: pw.MemoryImage(avatarBytes),
            fit: pw.BoxFit.cover,
          ),
        ),
      );
    }

    pw.Widget sectionTitleSimple(String title) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(width: 1, color: PdfColors.grey600),
          ),
        ),
        child: pw.Text(
          pdfText(title),
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
      );
    }

    pw.Widget sectionTitlePro(String title) {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 6),
        padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        color: PdfColors.green700,
        child: pw.Text(
          pdfText(title),
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );
    }

    pw.Widget paragraph(String value) {
      return pw.Text(
        pdfText(value.trim().isEmpty ? 'Chưa cập nhật' : value),
        style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
      );
    }

    pw.Widget infoLine(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Text(
          pdfText('$label: $value'),
          style: const pw.TextStyle(fontSize: 10.5),
        ),
      );
    }

    List<pw.Widget> simpleLayout() {
      return [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            avatarWidget(size: 92),
            pw.SizedBox(width: 18),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    pdfText(hoTen.toUpperCase()),
                    style: pw.TextStyle(
                      fontSize: 25,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    pdfText(viTriUngTuyen),
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    pdfText(tieuDeCv),
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        pw.SizedBox(height: 22),

        sectionTitleSimple('Thông tin cá nhân'),
        pw.SizedBox(height: 8),
        infoLine('Số điện thoại', soDienThoai),
        infoLine('Email', email),
        infoLine('Ngày sinh', ngaySinh),
        infoLine('Địa chỉ', diaChi),
        infoLine('Facebook', facebook),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Mục tiêu nghề nghiệp'),
        pw.SizedBox(height: 8),
        paragraph(mucTieu),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Học vấn'),
        pw.SizedBox(height: 8),
        paragraph(hocVan.isEmpty ? 'Chưa cập nhật' : hocVan),
        if (moTaHocVan.trim().isNotEmpty) ...[
          pw.SizedBox(height: 5),
          paragraph('Mô tả học vấn: $moTaHocVan'),
        ],

        pw.SizedBox(height: 18),

        sectionTitleSimple('Kinh nghiệm làm việc'),
        pw.SizedBox(height: 8),
        paragraph(kinhNghiem.isEmpty ? 'Chưa cập nhật' : kinhNghiem),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Kỹ năng'),
        pw.SizedBox(height: 8),
        paragraph(kyNang),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Chứng chỉ'),
        pw.SizedBox(height: 8),
        paragraph(chungChi.isEmpty ? 'Chưa cập nhật' : chungChi),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Hoạt động'),
        pw.SizedBox(height: 8),
        paragraph(hoatDong.isEmpty ? 'Chưa cập nhật' : hoatDong),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Danh hiệu'),
        pw.SizedBox(height: 8),
        paragraph(danhHieu.isEmpty ? 'Chưa cập nhật' : danhHieu),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Sở thích'),
        pw.SizedBox(height: 8),
        paragraph(soThich),

        pw.SizedBox(height: 18),

        sectionTitleSimple('Người giới thiệu'),
        pw.SizedBox(height: 8),
        paragraph(nguoiGioiThieu),
      ];
    }

    List<pw.Widget> proLayout() {
      return [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: 165,
              padding: const pw.EdgeInsets.all(14),
              color: PdfColors.grey200,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Center(child: avatarWidget(size: 95)),
                  pw.SizedBox(height: 14),

                  pw.Center(
                    child: pw.Text(
                      pdfText(hoTen.toUpperCase()),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 5),

                  pw.Center(
                    child: pw.Text(
                      pdfText(viTriUngTuyen),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),

                  pw.SizedBox(height: 18),

                  sectionTitlePro('LIÊN HỆ'),
                  infoLine('SĐT', soDienThoai),
                  infoLine('Email', email),
                  infoLine('Ngày sinh', ngaySinh),
                  infoLine('Địa chỉ', diaChi),
                  infoLine('Facebook', facebook),

                  pw.SizedBox(height: 14),

                  sectionTitlePro('KỸ NĂNG'),
                  paragraph(kyNang),

                  pw.SizedBox(height: 14),

                  sectionTitlePro('SỞ THÍCH'),
                  paragraph(soThich),

                  pw.SizedBox(height: 14),

                  sectionTitlePro('NGƯỜI GIỚI THIỆU'),
                  paragraph(nguoiGioiThieu),
                ],
              ),
            ),

            pw.SizedBox(width: 18),

            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(12),
                    color: PdfColors.green700,
                    child: pw.Text(
                      pdfText(tieuDeCv),
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Mục tiêu nghề nghiệp'),
                  pw.SizedBox(height: 8),
                  paragraph(mucTieu),

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Học vấn'),
                  pw.SizedBox(height: 8),
                  paragraph(hocVan.isEmpty ? 'Chưa cập nhật' : hocVan),
                  if (moTaHocVan.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 5),
                    paragraph('Mô tả học vấn: $moTaHocVan'),
                  ],

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Kinh nghiệm làm việc'),
                  pw.SizedBox(height: 8),
                  paragraph(kinhNghiem.isEmpty ? 'Chưa cập nhật' : kinhNghiem),

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Chứng chỉ'),
                  pw.SizedBox(height: 8),
                  paragraph(chungChi.isEmpty ? 'Chưa cập nhật' : chungChi),

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Hoạt động'),
                  pw.SizedBox(height: 8),
                  paragraph(hoatDong.isEmpty ? 'Chưa cập nhật' : hoatDong),

                  pw.SizedBox(height: 16),

                  sectionTitleSimple('Danh hiệu'),
                  pw.SizedBox(height: 8),
                  paragraph(danhHieu.isEmpty ? 'Chưa cập nhật' : danhHieu),
                ],
              ),
            ),
          ],
        ),
      ];
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          if (loaiMauCv.toLowerCase() == 'pro') {
            return proLayout();
          }
          return simpleLayout();
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> previewPdf(HoSoCvModel cv) async {
    await Printing.layoutPdf(
      name: fileName(cv),
      onLayout: (_) => buildPdfBytes(cv),
    );
  }

  static Future<void> sharePdf(HoSoCvModel cv) async {
    await Printing.sharePdf(
      bytes: await buildPdfBytes(cv),
      filename: fileName(cv),
    );
  }

  static String fileName(HoSoCvModel cv) {
    final tieuDeCv = cv.getValue([
      'tieuDeCv',
      'tieu_de_cv',
    ], defaultValue: 'CV');
    final normalized = CvDataUtils.removeVietnameseAccent(tieuDeCv)
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '');

    return '${normalized.isEmpty ? 'CV' : normalized}.pdf';
  }
}
