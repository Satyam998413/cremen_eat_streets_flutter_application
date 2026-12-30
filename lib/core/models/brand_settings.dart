import 'package:equatable/equatable.dart';

class BrandSettings extends Equatable {
  const BrandSettings({
    this.brandName = 'CREMEN',
    this.eyebrow = 'EAT STREET',
    this.tagline = 'Snacks',
    this.slogan = 'SURAT FAVOURITE • EAT ONCE, COME AGAIN!',
    this.website = 'cremen.in',
    this.company = 'CREMEN ENTERPRISES',
    this.address =
        'Cremen Enterprises, R-113, Shivnagar Society, Punagam, Surat – 395010, Gujarat',
    this.careEmail = 'cremenenterprises8413@gmail.com',
    this.fssaiNumber = '20726031007477',
    this.instagramUrl,
    this.youtubeUrl,
    this.whatsappNumber,
    this.contactPhone,
    this.contactEmail,
    this.mapsUrl,
    this.gstEnabled = true,
    this.gstRate = 5.0,
    this.gstFirmName = 'CREMEN ENTERPRISES',
    this.gstNumber = '24EMOPB4004H1ZF',
    this.gstStateCode = '24',
  });

  final String brandName;
  final String eyebrow;
  final String tagline;
  final String slogan;
  final String website;
  final String company;
  final String address;
  final String careEmail;
  final String fssaiNumber;
  final String? instagramUrl;
  final String? youtubeUrl;
  final String? whatsappNumber;
  final String? contactPhone;
  final String? contactEmail;
  final String? mapsUrl;
  final bool gstEnabled;
  final double gstRate;
  final String gstFirmName;
  final String gstNumber;
  final String gstStateCode;

  factory BrandSettings.fromJson(Map<String, dynamic> json) {
    return BrandSettings(
      brandName: (json['brand_name'] as String?) ?? 'CREMEN',
      eyebrow: (json['eyebrow'] as String?) ?? 'EAT STREET',
      tagline: (json['tagline'] as String?) ?? 'Snacks',
      slogan: (json['slogan'] as String?) ??
          'SURAT FAVOURITE • EAT ONCE, COME AGAIN!',
      website: (json['website'] as String?) ?? 'cremen.in',
      company: (json['company'] as String?) ?? 'CREMEN ENTERPRISES',
      address: (json['address'] as String?) ??
          'Cremen Enterprises, R-113, Shivnagar Society, Punagam, Surat – 395010, Gujarat',
      careEmail:
          (json['care_email'] as String?) ?? 'cremenenterprises8413@gmail.com',
      fssaiNumber: (json['fssai_number'] as String?) ?? '20726031007477',
      instagramUrl: json['instagram_url'] as String?,
      youtubeUrl: json['youtube_url'] as String?,
      whatsappNumber: json['whatsapp_number'] as String?,
      contactPhone: json['contact_phone'] as String?,
      contactEmail: json['contact_email'] as String?,
      mapsUrl: json['maps_url'] as String?,
      gstEnabled: (json['gst_enabled'] as bool?) ?? true,
      gstRate: ((json['gst_rate'] as num?) ?? 5.0).toDouble(),
      gstFirmName:
          (json['gst_firm_name'] as String?) ?? 'CREMEN ENTERPRISES',
      gstNumber: (json['gst_number'] as String?) ?? '24EMOPB4004H1ZF',
      gstStateCode: (json['gst_state_code'] as String?) ?? '24',
    );
  }

  @override
  List<Object?> get props => [
        brandName,
        eyebrow,
        tagline,
        slogan,
        website,
        company,
        fssaiNumber,
        gstEnabled,
        gstRate,
        gstFirmName,
        gstNumber,
      ];
}
