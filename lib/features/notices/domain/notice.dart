import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// Categories supported by Notice 101.
enum NoticeCategory {
  classes,
  exams,
  general;

  /// Parses a raw category string from the API into [NoticeCategory].
  static NoticeCategory fromRaw(String value) {
    return switch (value.toLowerCase()) {
      'classes' => NoticeCategory.classes,
      'exams' => NoticeCategory.exams,
      _ => NoticeCategory.general,
    };
  }
}

/// Primary list filter chip selection.
enum NoticeReadFilter { all, unread }

/// Immutable domain entity representing a single school notice.
@freezed
class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
    String? attachmentLabelEn,
    String? attachmentLabelBn,
  }) = _Notice;

  /// Returns the localized title for the active [languageCode].
  String localizedTitle(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  /// Returns the localized body for the active [languageCode].
  String localizedBody(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;

  /// Returns the localized attachment label, or `null` if no label is set.
  String? localizedAttachmentLabel(String languageCode) =>
      languageCode == 'bn' ? attachmentLabelBn : attachmentLabelEn;

  /// Whether this notice carries an external attachment link.
  bool get hasAttachment =>
      attachmentUrl != null && attachmentUrl!.trim().isNotEmpty;
}
