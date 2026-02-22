import 'package:equatable/equatable.dart';

enum HostAvailability { online, busy, offline }

class HostEntity extends Equatable {
  final String id;
  final String name;
  final String bio;
  final String? avatarUrl;
  final double audioRate;
  final double videoRate;
  final double messageRate;
  final HostAvailability availability;
  final bool isInCall;
  final double rating;
  final int totalReviews;
  final List<String> tags;

  const HostEntity({
    required this.id,
    required this.name,
    required this.bio,
    this.avatarUrl,
    required this.audioRate,
    required this.videoRate,
    required this.messageRate,
    required this.availability,
    required this.isInCall,
    required this.rating,
    required this.totalReviews,
    required this.tags,
  });

  bool get isAvailable => availability == HostAvailability.online && !isInCall;

  @override
  List<Object?> get props => [
        id,
        name,
        bio,
        avatarUrl,
        audioRate,
        videoRate,
        messageRate,
        availability,
        isInCall,
        rating,
        totalReviews,
        tags,
      ];
}
