import 'package:do_an_mobile/UngVien/models/ho_so_cv_model.dart';
import 'package:do_an_mobile/UngVien/utils/cv_pdf_helper.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class NtdCvFileActions {
  static HoSoCvModel _toModel(Map<String, dynamic> cv) {
    return HoSoCvModel.fromJson(Map<String, dynamic>.from(cv));
  }

  static Future<void> preview(
    BuildContext context,
    Map<String, dynamic> cv,
  ) async {
    final model = _toModel(cv);
    final screen = MediaQuery.of(context).size;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: screen.width >= 924 ? 900 : screen.width - 24,
            height: screen.height * 0.88,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  color: const Color(0xFF1B5E20),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'CV - ${model.hoTen}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PdfPreview(
                    build: (_) => CvPdfHelper.buildPdfBytes(model),
                    pdfFileName: CvPdfHelper.fileName(model),
                    allowPrinting: true,
                    allowSharing: true,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> download(
    BuildContext context,
    Map<String, dynamic> cv,
  ) async {
    final model = _toModel(cv);

    try {
      await CvPdfHelper.sharePdf(model);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã mở tùy chọn tải/chia sẻ CV PDF'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể tải CV: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
