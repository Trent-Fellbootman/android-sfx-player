class SfxItem {
  final String id;
  final String name;
  final String audioPath;
  final String? imagePath;
  final bool hasLightFx;
  final int lightDurationMicroseconds; // Duration in microseconds
  final int
  lightDelayMicroseconds; // Delay before flashlight starts in microseconds

  const SfxItem({
    required this.id,
    required this.name,
    required this.audioPath,
    this.imagePath,
    this.hasLightFx = false,
    this.lightDurationMicroseconds = 1000000, // 1000ms = 1,000,000 microseconds
    this.lightDelayMicroseconds = 0, // Default: no delay
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'audioPath': audioPath,
      'imagePath': imagePath,
      'hasLightFx': hasLightFx,
      'lightDurationMicroseconds': lightDurationMicroseconds,
      'lightDelayMicroseconds': lightDelayMicroseconds,
    };
  }

  factory SfxItem.fromJson(Map<String, dynamic> json) {
    return SfxItem(
      id: json['id'] as String,
      name: json['name'] as String,
      audioPath: json['audioPath'] as String,
      imagePath: json['imagePath'] as String?,
      hasLightFx: json['hasLightFx'] as bool? ?? false,
      lightDurationMicroseconds:
          json['lightDurationMicroseconds'] as int? ?? 1000000,
      lightDelayMicroseconds: json['lightDelayMicroseconds'] as int? ?? 0,
    );
  }

  SfxItem copyWith({
    String? id,
    String? name,
    String? audioPath,
    String? imagePath,
    bool? hasLightFx,
    int? lightDurationMicroseconds,
    int? lightDelayMicroseconds,
  }) {
    return SfxItem(
      id: id ?? this.id,
      name: name ?? this.name,
      audioPath: audioPath ?? this.audioPath,
      imagePath: imagePath ?? this.imagePath,
      hasLightFx: hasLightFx ?? this.hasLightFx,
      lightDurationMicroseconds:
          lightDurationMicroseconds ?? this.lightDurationMicroseconds,
      lightDelayMicroseconds:
          lightDelayMicroseconds ?? this.lightDelayMicroseconds,
    );
  }

  // Helper methods for UI display (convert microseconds to milliseconds)
  double get lightDurationMs => lightDurationMicroseconds / 1000.0;
  double get lightDelayMs => lightDelayMicroseconds / 1000.0;

  // Helper constructor from milliseconds
  static SfxItem createWithMs({
    required String id,
    required String name,
    required String audioPath,
    String? imagePath,
    bool hasLightFx = false,
    double lightDurationMs = 1000.0,
    double lightDelayMs = 0.0,
  }) {
    return SfxItem(
      id: id,
      name: name,
      audioPath: audioPath,
      imagePath: imagePath,
      hasLightFx: hasLightFx,
      lightDurationMicroseconds: (lightDurationMs * 1000).round(),
      lightDelayMicroseconds: (lightDelayMs * 1000).round(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SfxItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
