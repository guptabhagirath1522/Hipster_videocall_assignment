import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../domain/video_call_models.dart';
import 'video_call_providers.dart';

class VideoCallScreen extends ConsumerStatefulWidget {
  final String meetingId;

  const VideoCallScreen({super.key, required this.meetingId});

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  bool _isControlsVisible = true;
  bool _isMuted = false;
  bool _isVideoOff = false;
  VideoCallNotifier? _notifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Store the notifier reference for later use
      _notifier = ref.read(videoCallProvider.notifier);
      // Join the call after the widget is built
      _notifier?.joinCall(widget.meetingId);
    });

    // Hide controls after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isControlsVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    // Leave the call when the screen is disposed
    // Use the stored notifier reference instead of ref to avoid "disposed" error
    _notifier?.leaveCall();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _isControlsVisible = !_isControlsVisible;
    });

    if (_isControlsVisible) {
      // Auto-hide controls after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && _isControlsVisible) {
          setState(() {
            _isControlsVisible = false;
          });
        }
      });
    }
  }

  void _toggleMute() {
    _notifier?.toggleAudio();
    setState(() {
      _isMuted = !_isMuted;
    });
  }

  void _toggleVideo() {
    _notifier?.toggleVideo();
    setState(() {
      _isVideoOff = !_isVideoOff;
    });
  }

  void _switchCamera() {
    _notifier?.switchCamera();
  }

  void _toggleScreenShare() {
    _notifier?.toggleScreenShare();
  }

  void _endCall() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Call'),
        content: const Text('Are you sure you want to end this call?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _notifier?.leaveCall();
              context.go(AppRoutes.users);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('End Call'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videoCallState = ref.watch(videoCallProvider);

    // Listen to state changes
    ref.listen<VideoCallState>(videoCallProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () {
                if (mounted) {
                  _notifier?.clearError();
                }
              },
            ),
          ),
        );
      }

      if (next.callState == CallState.disconnected ||
          next.callState == CallState.error) {
        // Auto-navigate back if call ends or fails
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            context.go(AppRoutes.users);
          }
        });
      }
    });

    return WillPopScope(
      onWillPop: () async {
        // Handle back button - leave call and navigate to users list
        _notifier?.leaveCall();
        context.go(AppRoutes.users);
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: GestureDetector(
            onTap: _toggleControls,
            child: Stack(
              children: [
                // Video content
                _buildVideoContent(videoCallState),

                // Top bar with call info
                if (_isControlsVisible) _buildTopBar(videoCallState),

                // Bottom controls
                if (_isControlsVisible) _buildBottomControls(videoCallState),

                // Loading overlay
                if (videoCallState.callState == CallState.joining)
                  _buildLoadingOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoContent(VideoCallState state) {
    // Show initialization loading if not initialized
    if (!state.isInitialized) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text(
                'Initializing video call...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    final participants = state.participants;

    if (participants.isEmpty) {
      // Show only local video
      return _buildLocalVideoView();
    } else if (participants.length == 1) {
      // Show remote video with local video as overlay
      return Stack(
        children: [
          // Remote video (full screen)
          _buildRemoteVideoView(participants.first.uid),

          // Local video (small overlay)
          Positioned(top: 20, right: 20, child: _buildLocalVideoOverlay()),
        ],
      );
    } else {
      // Grid layout for multiple participants
      return _buildGridLayout(participants);
    }
  }

  Widget _buildLocalVideoView() {
    final videoCallState = ref.watch(videoCallProvider);
    if (!videoCallState.isInitialized) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.grey[900],
        child: _buildVideoOffPlaceholder('You'),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[900],
      child: _isVideoOff
          ? _buildVideoOffPlaceholder('You')
          : _notifier?.agoraService.createLocalVideoWidget() ??
                _buildVideoOffPlaceholder('You'),
    );
  }

  Widget _buildRemoteVideoView(int uid) {
    final videoCallState = ref.watch(videoCallProvider);
    if (!videoCallState.isInitialized) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.grey[900],
        child: _buildVideoOffPlaceholder('Remote User'),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[900],
      child:
          _notifier?.agoraService.createRemoteVideoWidget(uid) ??
          _buildVideoOffPlaceholder('Remote User'),
    );
  }

  Widget _buildLocalVideoOverlay() {
    final videoCallState = ref.watch(videoCallProvider);
    if (!videoCallState.isInitialized) {
      return Container(
        width: 120,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: _buildVideoOffPlaceholder('You'),
        ),
      );
    }

    return Container(
      width: 120,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: _isVideoOff
            ? _buildVideoOffPlaceholder('You')
            : _notifier?.agoraService.createLocalVideoWidget() ??
                  _buildVideoOffPlaceholder('You'),
      ),
    );
  }

  Widget _buildGridLayout(List<CallParticipant> participants) {
    final videoCallState = ref.watch(videoCallProvider);
    final totalParticipants = participants.length + 1; // +1 for local

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: totalParticipants <= 2 ? 1 : 2,
        childAspectRatio: 3 / 4,
      ),
      itemCount: totalParticipants,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Local video
          return Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: _isVideoOff || !videoCallState.isInitialized
                  ? _buildVideoOffPlaceholder('You')
                  : _notifier?.agoraService.createLocalVideoWidget() ??
                        _buildVideoOffPlaceholder('You'),
            ),
          );
        } else {
          // Remote video
          final participant = participants[index - 1];
          return Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: participant.isVideoEnabled && videoCallState.isInitialized
                  ? _notifier?.agoraService.createRemoteVideoWidget(
                          participant.uid,
                        ) ??
                        _buildVideoOffPlaceholder('User ${participant.uid}')
                  : _buildVideoOffPlaceholder('User ${participant.uid}'),
            ),
          );
        }
      },
    );
  }

  Widget _buildVideoOffPlaceholder(String name) {
    return Container(
      color: Colors.grey[800],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[600],
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Video off',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(VideoCallState state) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meeting: ${widget.meetingId}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getCallStateColor(state.callState),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getCallStateText(state.callState),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    if (state.callStats != null) ...[
                      const SizedBox(width: 16),
                      Text(
                        state.callStats!.formattedDuration,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${state.participants.length + 1} participants',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls(VideoCallState state) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: _isMuted ? Icons.mic_off : Icons.mic,
              isActive: !_isMuted,
              onPressed: _toggleMute,
            ),
            _buildControlButton(
              icon: _isVideoOff ? Icons.videocam_off : Icons.videocam,
              isActive: !_isVideoOff,
              onPressed: _toggleVideo,
            ),
            _buildControlButton(
              icon: Icons.flip_camera_ios,
              isActive: true,
              onPressed: _switchCamera,
            ),
            _buildControlButton(
              icon: state.isScreenSharing
                  ? Icons.stop_screen_share
                  : Icons.screen_share,
              isActive: state.isScreenSharing,
              onPressed: _toggleScreenShare,
            ),
            _buildControlButton(
              icon: Icons.call_end,
              isActive: false,
              isEndCall: true,
              onPressed: _endCall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    bool isEndCall = false,
  }) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isEndCall
            ? Colors.red
            : isActive
            ? Colors.white.withOpacity(0.2)
            : Colors.grey.withOpacity(0.3),
        border: Border.all(
          color: isActive ? Colors.white : Colors.grey,
          width: 1,
        ),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isEndCall
              ? Colors.white
              : (isActive ? Colors.white : Colors.grey[300]),
          size: 24,
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Joining call...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCallStateColor(CallState state) {
    switch (state) {
      case CallState.joined:
        return Colors.green;
      case CallState.joining:
      case CallState.reconnecting:
        return Colors.orange;
      case CallState.error:
      case CallState.disconnected:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getCallStateText(CallState state) {
    switch (state) {
      case CallState.joined:
        return 'Connected';
      case CallState.joining:
        return 'Connecting...';
      case CallState.reconnecting:
        return 'Reconnecting...';
      case CallState.error:
        return 'Connection error';
      case CallState.disconnected:
        return 'Disconnected';
      default:
        return 'Unknown';
    }
  }
}
