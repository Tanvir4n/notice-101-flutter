import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Data transfer object for a notice returned by the mock API.
@freezed
class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
    @JsonKey(name: 'attachment_label_en') String? attachmentLabelEn,
    @JsonKey(name: 'attachment_label_bn') String? attachmentLabelBn,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  /// Maps this DTO to a clean [Notice] domain model.
  Notice toDomain() {
    return Notice(
      id: id,
      category: NoticeCategory.fromRaw(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead,
      attachmentUrl: attachmentUrl,
      attachmentLabelEn: attachmentLabelEn,
      attachmentLabelBn: attachmentLabelBn,
    );
  }
}

/// Envelope returned by `GET /notices`.
@freezed
class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}
