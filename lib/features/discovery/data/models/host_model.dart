import '../../domain/entities/host_entity.dart';

class HostModel extends HostEntity {
  const HostModel({
    required super.id,
    required super.name,
    required super.bio,
    super.avatarUrl,
    required super.audioRate,
    required super.videoRate,
    required super.messageRate,
    required super.availability,
    required super.isInCall,
    required super.rating,
    required super.totalReviews,
    required super.tags,
  });

  factory HostModel.fromJson(Map<String, dynamic> json) {
    return HostModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
      audioRate: (json['audio_rate'] as num?)?.toDouble() ?? 0.0,
      videoRate: (json['video_rate'] as num?)?.toDouble() ?? 0.0,
      messageRate: (json['message_rate'] as num?)?.toDouble() ?? 0.0,
      availability: _parseAvailability(json['availability']),
      isInCall: json['is_in_call'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bio': bio,
      'avatar_url': avatarUrl,
      'audio_rate': audioRate,
      'video_rate': videoRate,
      'message_rate': messageRate,
      'availability': availability.name,
      'is_in_call': isInCall,
      'rating': rating,
      'total_reviews': totalReviews,
      'tags': tags,
    };
  }

  static HostAvailability _parseAvailability(dynamic value) {
    if (value == null) return HostAvailability.offline;
    final str = value.toString().toLowerCase();
    return HostAvailability.values.firstWhere(
      (e) => e.name == str,
      orElse: () => HostAvailability.offline,
    );
  }

  HostModel copyWith({
    String? id,
    String? name,
    String? bio,
    String? avatarUrl,
    double? audioRate,
    double? videoRate,
    double? messageRate,
    HostAvailability? availability,
    bool? isInCall,
    double? rating,
    int? totalReviews,
    List<String>? tags,
  }) {
    return HostModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      audioRate: audioRate ?? this.audioRate,
      videoRate: videoRate ?? this.videoRate,
      messageRate: messageRate ?? this.messageRate,
      availability: availability ?? this.availability,
      isInCall: isInCall ?? this.isInCall,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      tags: tags ?? this.tags,
    );
  }
}
