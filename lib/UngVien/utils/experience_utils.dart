import 'dart:convert';

class ExperienceEntry {
  const ExperienceEntry({
    this.position = '',
    this.company = '',
    this.from = '',
    this.to = '',
    this.description = '',
  });

  final String position;
  final String company;
  final String from;
  final String to;
  final String description;

  bool get isEmpty =>
      position.trim().isEmpty &&
      company.trim().isEmpty &&
      from.trim().isEmpty &&
      to.trim().isEmpty &&
      description.trim().isEmpty;

  String get timeRange {
    if (from.trim().isEmpty && to.trim().isEmpty) return '';
    if (from.trim().isEmpty) return to.trim();
    if (to.trim().isEmpty) return '$from - Hiện tại';
    return '$from - $to';
  }

  List<String> get descriptionLines {
    final normalized = description
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(';', '\n');

    return normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }
}

class ExperienceUtils {
  static List<ExperienceEntry> parse(dynamic raw) {
    if (raw == null) return const [];

    if (raw is Map) {
      final entry = _fromMap(Map<String, dynamic>.from(raw));
      return entry.isEmpty ? const [] : [entry];
    }

    if (raw is List) {
      return raw
          .map((item) {
            if (item is Map) return _fromMap(Map<String, dynamic>.from(item));
            return _fromPlainText(item?.toString() ?? '');
          })
          .where((entry) => !entry.isEmpty)
          .toList();
    }

    final text = raw.toString().trim();
    if (text.isEmpty) return const [];

    try {
      final decoded = jsonDecode(text);
      return parse(decoded);
    } catch (_) {
      final entry = _fromPlainText(text);
      return entry.isEmpty ? const [] : [entry];
    }
  }

  static String toDisplayText(dynamic raw) {
    final entries = parse(raw);
    if (entries.isEmpty) return 'Chưa cập nhật';

    return entries
        .map((entry) {
          final header = [
            entry.position,
            entry.company,
            entry.timeRange,
          ].where((value) => value.trim().isNotEmpty).join(' - ');

          final lines = entry.descriptionLines;
          if (header.isEmpty) return lines.join('\n');
          if (lines.isEmpty) return header;
          return '$header\n${lines.join('\n')}';
        })
        .join('\n\n');
  }

  static String encodeSingle({
    required String position,
    required String company,
    required String from,
    required String to,
    required String description,
  }) {
    return jsonEncode({
      'viTri': position.trim(),
      'tenCongTy': company.trim(),
      'tu': from.trim(),
      'den': to.trim(),
      'moTa': description.trim(),
    });
  }

  static ExperienceEntry _fromMap(Map<String, dynamic> map) {
    return ExperienceEntry(
      position: _firstValue(map, ['viTri', 'vi_tri', 'position', 'title']),
      company: _firstValue(map, [
        'tenCongTy',
        'ten_cong_ty',
        'congTy',
        'company',
      ]),
      from: _firstValue(map, ['tu', 'from', 'start', 'startDate']),
      to: _firstValue(map, ['den', 'to', 'end', 'endDate']),
      description: _firstValue(map, ['moTa', 'mo_ta', 'description', 'desc']),
    );
  }

  static ExperienceEntry _fromPlainText(String text) {
    final normalized = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();

    if (normalized.isEmpty) return const ExperienceEntry();

    return ExperienceEntry(
      position: 'Kinh nghiệm / học tập',
      description: normalized,
    );
  }

  static String _firstValue(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }
}
