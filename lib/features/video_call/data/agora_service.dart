import 'dart:async';
import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import '../domain/video_call_models.dart';
import 'package:flutter/widgets.dart' show Widget;

class AgoraService {
  static const String appId = '9d02fb4a88d0442095975a06c1070d41';

  late RtcEngine _engine;
  final StreamController<CallState> _callStateController =
      StreamController<CallState>.broadcast();
  final StreamController<List<CallParticipant>> _participantsController =
      StreamController<List<CallParticipant>>.broadcast();
  final StreamController<CallStats> _statsController =
      StreamController<CallStats>.broadcast();

  final Map<int, CallParticipant> _participants = {};
  CallState _currentState = CallState.idle;
  VideoCallConfig? _currentConfig;
  Timer? _statsTimer;
  DateTime? _callStartTime;

  // Local media state tracking
  bool _isLocalVideoEnabled = true;
  bool _isLocalAudioEnabled = true;

  // Streams
  Stream<CallState> get callStateStream => _callStateController.stream;
  Stream<List<CallParticipant>> get participantsStream =>
      _participantsController.stream;
  Stream<CallStats> get statsStream => _statsController.stream;

  // Getters
  CallState get currentState => _currentState;
  List<CallParticipant> get participants => _participants.values.toList();
  VideoCallConfig? get currentConfig => _currentConfig;
  bool get isLocalVideoEnabled => _isLocalVideoEnabled;
  bool get isLocalAudioEnabled => _isLocalAudioEnabled;

  Future<void> initialize() async {
    try {
      // Request permissions
      await _requestPermissions();

      // Create RTC engine
      _engine = createAgoraRtcEngine();
      await _engine.initialize(
        RtcEngineContext(
          appId: appId, // Using demo app ID
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      // Register event handlers
      _registerEventHandlers();

      // Enable video
      await _engine.enableVideo();

      log('AgoraService initialized successfully');
    } catch (e) {
      log('Failed to initialize AgoraService: $e');
      throw Exception('Failed to initialize video call service: $e');
    }
  }

  Future<void> _requestPermissions() async {
    await [Permission.microphone, Permission.camera].request();
  }

  void _registerEventHandlers() {
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          log('Local user joined channel: ${connection.channelId}');
          _updateCallState(CallState.joined);
          _callStartTime = DateTime.now();
          _startStatsTimer();
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          log('Remote user joined: $remoteUid');
          _participants[remoteUid] = CallParticipant(
            uid: remoteUid,
            isVideoEnabled: true,
            isAudioEnabled: true,
            joinedAt: DateTime.now(),
          );
          _participantsController.add(participants);
        },
        onUserOffline:
            (
              RtcConnection connection,
              int remoteUid,
              UserOfflineReasonType reason,
            ) {
              log('Remote user left: $remoteUid');
              _participants.remove(remoteUid);
              _participantsController.add(participants);
            },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          log('Token will expire, need to renew');
        },
        onConnectionStateChanged:
            (
              RtcConnection connection,
              ConnectionStateType state,
              ConnectionChangedReasonType reason,
            ) {
              log('Connection state changed: $state, reason: $reason');
              switch (state) {
                case ConnectionStateType.connectionStateConnecting:
                  _updateCallState(CallState.joining);
                  break;
                case ConnectionStateType.connectionStateConnected:
                  _updateCallState(CallState.joined);
                  break;
                case ConnectionStateType.connectionStateReconnecting:
                  _updateCallState(CallState.reconnecting);
                  break;
                case ConnectionStateType.connectionStateDisconnected:
                  _updateCallState(CallState.disconnected);
                  break;
                case ConnectionStateType.connectionStateFailed:
                  _updateCallState(CallState.error);
                  break;
              }
            },
        onRtcStats: (RtcConnection connection, RtcStats stats) {
          // Update call statistics
        },
        onRemoteVideoStateChanged:
            (
              RtcConnection connection,
              int remoteUid,
              RemoteVideoState state,
              RemoteVideoStateReason reason,
              int elapsed,
            ) {
              if (_participants.containsKey(remoteUid)) {
                _participants[remoteUid] = _participants[remoteUid]!.copyWith(
                  isVideoEnabled:
                      state == RemoteVideoState.remoteVideoStateStarting ||
                      state == RemoteVideoState.remoteVideoStateDecoding,
                );
                _participantsController.add(participants);
              }
            },
        onRemoteAudioStateChanged:
            (
              RtcConnection connection,
              int remoteUid,
              RemoteAudioState state,
              RemoteAudioStateReason reason,
              int elapsed,
            ) {
              if (_participants.containsKey(remoteUid)) {
                _participants[remoteUid] = _participants[remoteUid]!.copyWith(
                  isAudioEnabled:
                      state == RemoteAudioState.remoteAudioStateStarting ||
                      state == RemoteAudioState.remoteAudioStateDecoding,
                );
                _participantsController.add(participants);
              }
            },
      ),
    );
  }

  Future<void> joinChannel(VideoCallConfig config) async {
    try {
      _currentConfig = config;
      _updateCallState(CallState.joining);

      // Set video configuration based on quality
      await _setVideoConfiguration(config.videoQuality);

      // Join channel
      await _engine.joinChannel(
        token: config.token ?? '',
        channelId: config.channelName,
        uid: config.uid,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );

      log('Joining channel: ${config.channelName}');
    } catch (e) {
      log('Failed to join channel: $e');
      _updateCallState(CallState.error);
      throw Exception('Failed to join video call: $e');
    }
  }

  Future<void> leaveChannel() async {
    try {
      await _engine.leaveChannel();
      _participants.clear();
      _participantsController.add(participants);
      _updateCallState(CallState.idle);
      _stopStatsTimer();
      _callStartTime = null;
      _currentConfig = null;

      // Reset media states
      _isLocalVideoEnabled = true;
      _isLocalAudioEnabled = true;

      log('Left channel');
    } catch (e) {
      log('Failed to leave channel: $e');
      throw Exception('Failed to leave video call: $e');
    }
  }

  Future<void> toggleLocalVideo() async {
    try {
      _isLocalVideoEnabled = !_isLocalVideoEnabled;
      await _engine.enableLocalVideo(_isLocalVideoEnabled);
      log('Local video ${_isLocalVideoEnabled ? "enabled" : "disabled"}');
    } catch (e) {
      log('Failed to toggle video: $e');
      // Revert state on failure
      _isLocalVideoEnabled = !_isLocalVideoEnabled;
    }
  }

  Future<void> toggleLocalAudio() async {
    try {
      _isLocalAudioEnabled = !_isLocalAudioEnabled;
      await _engine.enableLocalAudio(_isLocalAudioEnabled);
      log('Local audio ${_isLocalAudioEnabled ? "enabled" : "disabled"}');
    } catch (e) {
      log('Failed to toggle audio: $e');
      // Revert state on failure
      _isLocalAudioEnabled = !_isLocalAudioEnabled;
    }
  }

  Future<void> enableLocalVideo(bool enable) async {
    try {
      _isLocalVideoEnabled = enable;
      await _engine.enableLocalVideo(_isLocalVideoEnabled);
      log('Local video ${_isLocalVideoEnabled ? "enabled" : "disabled"}');
    } catch (e) {
      log('Failed to ${enable ? "enable" : "disable"} video: $e');
      // Revert state on failure
      _isLocalVideoEnabled = !_isLocalVideoEnabled;
    }
  }

  Future<void> enableLocalAudio(bool enable) async {
    try {
      _isLocalAudioEnabled = enable;
      await _engine.enableLocalAudio(_isLocalAudioEnabled);
      log('Local audio ${_isLocalAudioEnabled ? "enabled" : "disabled"}');
    } catch (e) {
      log('Failed to ${enable ? "enable" : "disable"} audio: $e');
      // Revert state on failure
      _isLocalAudioEnabled = !_isLocalAudioEnabled;
    }
  }

  Future<void> switchCamera() async {
    try {
      await _engine.switchCamera();
    } catch (e) {
      log('Failed to switch camera: $e');
    }
  }

  Future<void> startScreenShare() async {
    try {
      // Note: Screen sharing implementation depends on platform
      // This is a placeholder for the screen sharing functionality
      log('Screen sharing not implemented in this demo');
    } catch (e) {
      log('Failed to start screen share: $e');
    }
  }

  Future<void> stopScreenShare() async {
    try {
      // Placeholder for stopping screen share
      log('Stop screen sharing not implemented in this demo');
    } catch (e) {
      log('Failed to stop screen share: $e');
    }
  }

  Future<void> _setVideoConfiguration(VideoQuality quality) async {
    VideoEncoderConfiguration config;

    switch (quality) {
      case VideoQuality.low:
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 320, height: 240),
          frameRate: 15,
          bitrate: 200,
        );
        break;
      case VideoQuality.medium:
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 640, height: 480),
          frameRate: 15,
          bitrate: 500,
        );
        break;
      case VideoQuality.high:
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 1280, height: 720),
          frameRate: 30,
          bitrate: 1000,
        );
        break;
    }

    await _engine.setVideoEncoderConfiguration(config);
  }

  void _updateCallState(CallState newState) {
    _currentState = newState;
    _callStateController.add(newState);
  }

  void _startStatsTimer() {
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_callStartTime != null) {
        final duration = DateTime.now().difference(_callStartTime!).inSeconds;
        final stats = CallStats(
          duration: duration,
          participantsCount: _participants.length + 1, // +1 for local user
          networkQuality: 'Good', // Simplified for demo
          bitrate: 500, // Simplified for demo
        );
        _statsController.add(stats);
      }
    });
  }

  void _stopStatsTimer() {
    _statsTimer?.cancel();
    _statsTimer = null;
  }

  Widget createLocalVideoWidget() {
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: _engine,
        canvas: const VideoCanvas(uid: 0),
      ),
    );
  }

  Widget createRemoteVideoWidget(int uid) {
    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: _engine,
        canvas: VideoCanvas(uid: uid),
        connection: RtcConnection(channelId: _currentConfig?.channelName),
      ),
    );
  }

  Future<void> dispose() async {
    try {
      _statsTimer?.cancel();
      await _callStateController.close();
      await _participantsController.close();
      await _statsController.close();
      await _engine.leaveChannel();
      await _engine.release();
      log('AgoraService disposed');
    } catch (e) {
      log('Error disposing AgoraService: $e');
    }
  }
}
