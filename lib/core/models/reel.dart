import 'package:equatable/equatable.dart';
import '../config/app_config.dart';

class ReelModel extends Equatable {
  const ReelModel({
    required this.id,
    required this.title,
    required this.videoPath,
    required this.createdAt,
    this.caption,
    this.thumbnailPath,
  });

  final String id;
  final String title;
  final String? caption;
  final String videoPath;
  final String? thumbnailPath;
  final DateTime createdAt;

  String get videoUrl {
    if (videoPath.startsWith('http://') || videoPath.startsWith('https://')) {
      return videoPath;
    }
    final clean = videoPath.replaceFirst(RegExp(r'^/+'), '');
    return '${AppConfig.supabaseUrl}/storage/v1/object/public/cremen_media/$clean';
  }

  String? get thumbnailUrl {
    if (thumbnailPath == null || thumbnailPath!.trim().isEmpty) return null;
    if (thumbnailPath!.startsWith('http://') ||
        thumbnailPath!.startsWith('https://')) {
      return thumbnailPath;
    }
    final clean = thumbnailPath!.replaceFirst(RegExp(r'^/+'), '');
    return '${AppConfig.supabaseUrl}/storage/v1/object/public/cremen_media/$clean';
  }

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    return ReelModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      caption: json['caption'] as String?,
      videoPath: (json['video_path'] as String?) ?? '',
      thumbnailPath: json['thumbnail_path'] as String?,
      createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, title, videoPath, createdAt];
}
