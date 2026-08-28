class SecretCodeModel {
  final int id;
  final String code;
  final String titleAr;
  final String titleEn;
  final String category; // HARDWARE, BATTERY, NETWORK, CALLS, SYSTEM, PERFORMANCE, DESTRUCTIVE
  final String oem; // UNIVERSAL, SAMSUNG, XIAOMI, HUAWEI, BBK, SONY, ASUS, APPLE, GOOGLE, MOTOROLA, NOKIA
  final int risk; // 0 (Safe), 1 (Medium), 2 (Critical/Destructive)
  final String proto; // MMI, USSD, BROADCAST, CALCULATOR
  final String descAr;
  final String descEn;
  final List<String> tags;

  SecretCodeModel({
    required this.id,
    required this.code,
    required this.titleAr,
    required this.titleEn,
    required this.category,
    required this.oem,
    required this.risk,
    required this.proto,
    required this.descAr,
    required this.descEn,
    required this.tags,
  });

  factory SecretCodeModel.fromJson(Map<String, dynamic> json) {
    return SecretCodeModel(
      id: json['id'] as int,
      code: json['code'] as String,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      category: json['category'] as String? ?? 'SYSTEM',
      oem: json['oem'] as String? ?? 'UNIVERSAL',
      risk: json['risk'] as int? ?? 0,
      proto: json['proto'] as String? ?? 'MMI',
      descAr: json['desc_ar'] as String? ?? '',
      descEn: json['desc_en'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  String localizedTitle(String langCode) => langCode == 'ar' ? titleAr : titleEn;
  String localizedDesc(String langCode) => langCode == 'ar' ? descAr : descEn;
}
