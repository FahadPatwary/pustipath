class BadgeModel {
  final String id;
  final String? nameBn;
  final String? nameEn;
  final String? iconUrl;
  final Map<String, dynamic>? requirements;
  final int xpBonus;

  const BadgeModel({
    required this.id,
    this.nameBn,
    this.nameEn,
    this.iconUrl,
    this.requirements,
    this.xpBonus = 50,
  });

  factory BadgeModel.fromJson(Map<String, dynamic> json) => BadgeModel(
        id: json['id'] as String,
        nameBn: json['name_bn'] as String?,
        nameEn: json['name_en'] as String?,
        iconUrl: json['icon_url'] as String?,
        requirements: json['requirements'] as Map<String, dynamic>?,
        xpBonus: json['xp_bonus'] as int? ?? 50,
      );

  String displayName(String locale) =>
      (locale == 'bn' ? nameBn : nameEn) ?? nameEn ?? nameBn ?? '';
}
