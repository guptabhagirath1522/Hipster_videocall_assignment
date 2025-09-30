enum CallState { idle, joining, joined, reconnecting, disconnected, error }

enum VideoQuality { low, medium, high }

class CallParticipant {
  final int uid;
  final String? name;
  final bool isVideoEnabled;
  final bool isAudioEnabled;
  final DateTime joinedAt;

  const CallParticipant({
    required this.uid,
    this.name,
    required this.isVideoEnabled,
    required this.isAudioEnabled,
    required this.joinedAt,
  });

  CallParticipant copyWith({
    int? uid,
    String? name,
    bool? isVideoEnabled,
    bool? isAudioEnabled,
    DateTime? joinedAt,
  }) {
    return CallParticipant(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

class VideoCallConfig {
  final String appId;
  final String channelName;
  final String? token;
  final int uid;
  final VideoQuality videoQuality;

  const VideoCallConfig({
    required this.appId,
    required this.channelName,
    this.token,
    required this.uid,
    this.videoQuality = VideoQuality.medium,
  });

  VideoCallConfig copyWith({
    String? appId,
    String? channelName,
    String? token,
    int? uid,
    VideoQuality? videoQuality,
  }) {
    return VideoCallConfig(
      appId: appId ?? this.appId,
      channelName: channelName ?? this.channelName,
      token: token ?? this.token,
      uid: uid ?? this.uid,
      videoQuality: videoQuality ?? this.videoQuality,
    );
  }
}

class CallStats {
  final int duration; // in seconds
  final int participantsCount;
  final String networkQuality;
  final int bitrate;

  const CallStats({
    required this.duration,
    required this.participantsCount,
    required this.networkQuality,
    required this.bitrate,
  });

  String get formattedDuration {
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
