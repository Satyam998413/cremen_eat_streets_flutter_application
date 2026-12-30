import 'package:equatable/equatable.dart';
import '../config/app_config.dart';

class StoreMarketplaceLink extends Equatable {
  const StoreMarketplaceLink({
    required this.id,
    required this.platform,
    required this.url,
    this.logoPath,
    this.sortOrder = 0,
  });

  final String id;
  final String platform;
  final String url;
  final String? logoPath;
  final int sortOrder;

  String? get logoUrl {
    if (logoPath == null || logoPath!.trim().isEmpty) return null;
    if (logoPath!.startsWith('http://') || logoPath!.startsWith('https://')) {
      return logoPath;
    }
    final clean = logoPath!.replaceFirst(RegExp(r'^/+'), '');
    return '${AppConfig.supabaseUrl}/storage/v1/object/public/cremen-media/$clean';
  }

  factory StoreMarketplaceLink.fromJson(Map<String, dynamic> json) {
    return StoreMarketplaceLink(
      id: (json['id'] as String?) ?? '',
      platform: (json['platform'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      logoPath: json['logo_path'] as String?,
      sortOrder: (json['sort_order'] as int?) ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, platform, url, logoPath, sortOrder];
}
