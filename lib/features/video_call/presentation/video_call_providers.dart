import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/agora_service.dart';
import '../domain/video_call_models.dart';

// Agora service provider
final agoraServiceProvider = Provider<AgoraService>((ref) {
  final service = AgoraService();
  ref.onDispose(() => service.dispose());
  return service;
});

// Video call state
class VideoCallState {
  final CallState callState;
  final List<CallParticipant> participants;
  final CallStats? callStats;
  final bool isLocalVideoEnabled;
  final bool isLocalAudioEnabled;
  final bool isScreenSharing;
  final String? error;
  final VideoCallConfig? config;
  final bool isInitialized;
  final bool isInitializing;

  const VideoCallState({
    this.callState = CallState.idle,
    this.participants = const [],
    this.callStats,
    this.isLocalVideoEnabled = true,
    this.isLocalAudioEnabled = true,
    this.isScreenSharing = false,
    this.error,
    this.config,
    this.isInitialized = false,
    this.isInitializing = false,
  });

  VideoCallState copyWith({
    CallState? callState,
    List<CallParticipant>? participants,
    CallStats? callStats,
    bool? isLocalVideoEnabled,
    bool? isLocalAudioEnabled,
    bool? isScreenSharing,
    String? error,
    VideoCallConfig? config,
    bool? isInitialized,
    bool? isInitializing,
  }) {
    return VideoCallState(
      callState: callState ?? this.callState,
      participants: participants ?? this.participants,
      callStats: callStats ?? this.callStats,
      isLocalVideoEnabled: isLocalVideoEnabled ?? this.isLocalVideoEnabled,
      isLocalAudioEnabled: isLocalAudioEnabled ?? this.isLocalAudioEnabled,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
      error: error,
      config: config ?? this.config,
      isInitialized: isInitialized ?? this.isInitialized,
      isInitializing: isInitializing ?? this.isInitializing,
    );
  }
}

// Video call notifier
class VideoCallNotifier extends StateNotifier<VideoCallState> {
  final AgoraService _agoraService;

  VideoCallNotifier(this._agoraService) : super(const VideoCallState()) {
    _initializeService();
    _listenToServiceStreams();
  }

  Future<void> _initializeService() async {
    if (state.isInitialized || state.isInitializing) return;

    state = state.copyWith(isInitializing: true);
    try {
      await _agoraService.initialize();
      state = state.copyWith(isInitialized: true, isInitializing: false);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isInitialized: false,
        isInitializing: false,
      );
    }
  }

  void _listenToServiceStreams() {
    // Listen to call state changes
    _agoraService.callStateStream.listen((callState) {
      state = state.copyWith(callState: callState);
    });

    // Listen to participants changes
    _agoraService.participantsStream.listen((participants) {
      state = state.copyWith(participants: participants);
    });

    // Listen to call stats
    _agoraService.statsStream.listen((stats) {
      state = state.copyWith(callStats: stats);
    });
  }

  Future<void> joinCall(String meetingId) async {
    try {
      // Ensure the service is initialized before joining
      if (!state.isInitialized) {
        if (!state.isInitializing) {
          await _initializeService();
        } else {
          // Wait for initialization to complete
          while (state.isInitializing) {
            await Future.delayed(const Duration(milliseconds: 100));
          }
        }
      }

      // Check if initialization was successful
      if (!state.isInitialized) {
        throw Exception('Failed to initialize video call service');
      }

      // Generate a random UID for the user
      final uid = Random().nextInt(100000) + 1;

      // Get token for the channel (in production, call your backend)
      String? token;
      try {
        // For production, replace this with your token generation service
        // token = await _getTokenFromServer(meetingId, uid);
        token = null; // Using null for demo/testing
      } catch (e) {
        // Fallback to null token for testing
        token = null;
      }

      final config = VideoCallConfig(
        appId: AgoraService.appId,
        channelName: meetingId,
        uid: uid,
        token: token,
        videoQuality: VideoQuality.medium,
      );

      state = state.copyWith(config: config);
      await _agoraService.joinChannel(config);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // Future method to get token from your backend
  // Future<String> _getTokenFromServer(String channelName, int uid) async {
  //   final response = await http.post(
  //     Uri.parse('YOUR_BACKEND_URL/api/agora-token'),
  //     headers: {'Content-Type': 'application/json'},
  //     body: jsonEncode({
  //       'channelName': channelName,
  //       'uid': uid,
  //     }),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(response.body);
  //     return data['token'];
  //   }
  //   throw Exception('Failed to get token');
  // }

  Future<void> leaveCall() async {
    try {
      if (state.isInitialized) {
        await _agoraService.leaveChannel();
      }
      state = state.copyWith(
        callState: CallState.idle,
        participants: [],
        callStats: null,
        config: null,
        error: null,
        isLocalVideoEnabled: true,
        isLocalAudioEnabled: true,
        isScreenSharing: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleVideo() async {
    if (!state.isInitialized) return;
    try {
      await _agoraService.toggleLocalVideo();
      state = state.copyWith(isLocalVideoEnabled: !state.isLocalVideoEnabled);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleAudio() async {
    if (!state.isInitialized) return;
    try {
      await _agoraService.toggleLocalAudio();
      state = state.copyWith(isLocalAudioEnabled: !state.isLocalAudioEnabled);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> switchCamera() async {
    if (!state.isInitialized) return;
    try {
      await _agoraService.switchCamera();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleScreenShare() async {
    if (!state.isInitialized) return;
    try {
      if (state.isScreenSharing) {
        await _agoraService.stopScreenShare();
      } else {
        await _agoraService.startScreenShare();
      }
      state = state.copyWith(isScreenSharing: !state.isScreenSharing);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  // Ensure initialization before returning service
  Future<void> ensureInitialized() async {
    if (!state.isInitialized && !state.isInitializing) {
      await _initializeService();
    } else if (state.isInitializing) {
      // Wait for initialization to complete
      while (state.isInitializing) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  AgoraService get agoraService => _agoraService;
}

// Video call provider
final videoCallProvider =
    StateNotifierProvider<VideoCallNotifier, VideoCallState>((ref) {
      final agoraService = ref.watch(agoraServiceProvider);
      return VideoCallNotifier(agoraService);
    });
