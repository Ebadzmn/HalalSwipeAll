class AzuraUsage {
  final int limit;
  final int remaining;
  final DateTime? resetsAt;

  const AzuraUsage({required this.limit, required this.remaining, this.resetsAt});

  factory AzuraUsage.fromJson(Map<String, dynamic> json) => AzuraUsage(
        limit: (json['limit'] as num?)?.toInt() ?? 0,
        remaining: (json['remaining'] as num?)?.toInt() ?? 0,
        resetsAt: DateTime.tryParse(json['resetsAt']?.toString() ?? '')?.toLocal(),
      );
}

class AzuraSettings {
  final bool hasConsented;
  final bool shareMyProfile;
  final bool shareMatchProfile;
  final AzuraUsage usage;

  const AzuraSettings({
    required this.hasConsented,
    required this.shareMyProfile,
    required this.shareMatchProfile,
    required this.usage,
  });

  factory AzuraSettings.fromJson(Map<String, dynamic> json) => AzuraSettings(
        hasConsented: json['hasConsented'] == true,
        shareMyProfile: json['shareMyProfile'] == true,
        shareMatchProfile: json['shareMatchProfile'] == true,
        usage: AzuraUsage.fromJson(Map<String, dynamic>.from(json['usage'] as Map? ?? const {})),
      );
}
