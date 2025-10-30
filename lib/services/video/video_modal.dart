// lib/services/video/video_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../models/profile.dart';
import '../../providers/premium_status_provider.dart';
import 'video_service.dart';

class VideoModal extends ConsumerStatefulWidget {
  final Profile profile;
  final Duration? maxDuration;
  
  const VideoModal({
    super.key,
    required this.profile,
    this.maxDuration,
  });

  @override
  ConsumerState<VideoModal> createState() => _VideoModalState();
}

class _VideoModalState extends ConsumerState<VideoModal> {
  final VideoService _videoService = VideoService();
  bool _isConnected = false;
  Duration _callDuration = Duration.zero;
  Timer? _durationTimer;
  Timer? _maxDurationTimer;

  @override
  void initState() {
    super.initState();
    _initializeCall();
  }

  void _initializeCall() async {
    try {
      await _videoService.initialize();
      await _videoService.connect(widget.profile.id);
      
      setState(() {
        _isConnected = true;
      });
      
      // Start duration timer
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _callDuration += const Duration(seconds: 1);
        });
      });

      // Start max duration timer for Gold members
      if (widget.maxDuration != null) {
        _maxDurationTimer = Timer(widget.maxDuration!, () {
          _endCall();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('1-minute video call limit reached. Upgrade to Platinum for unlimited calls.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        });
      }
    } catch (e) {
      print('Failed to initialize video call: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to connect: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _endCall() {
    _durationTimer?.cancel();
    _maxDurationTimer?.cancel();
    _videoService.disconnect();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _toggleVideo() {
    setState(() {
      _videoService.toggleVideo();
    });
  }

  void _toggleAudio() {
    setState(() {
      _videoService.toggleAudio();
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    
    if (duration.inHours > 0) {
      final hours = twoDigits(duration.inHours);
      return "$hours:$minutes:$seconds";
    }
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumStatusProvider);
    
    return SafeArea(
      child: Container(
        margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundImage: widget.profile.profilePicture != null
                        ? AssetImage(widget.profile.profilePicture!)
                        : const AssetImage('assets/images/default_avatar.png'),
                    radius: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.profile.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _isConnected ? 'Connected' : 'Connecting...',
                          style: TextStyle(
                            color: _isConnected ? Colors.green : Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        _formatDuration(_callDuration),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.maxDuration != null && premium.isGold)
                        Text(
                          ' / ${_formatDuration(widget.maxDuration!)}',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Video area
            Expanded(
              child: Container(
                margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
                child: Stack(
                  children: [
                    // Remote video
                    _videoService.remoteVideoRenderer(),
                    
                    // Local video preview
                    if (_isConnected)
                      Positioned(
                        bottom: 100,
                        right: 16,
                        width: 120,
                        height: 160,
                        child: Container(
                          margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: _videoService.localVideoRenderer(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            // Controls
            Container(
              margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.9),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Video toggle
                  _ControlButton(
                    icon: _videoService.isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                    label: _videoService.isVideoEnabled ? 'Video On' : 'Video Off',
                    backgroundColor: _videoService.isVideoEnabled 
                        ? Colors.white.withOpacity(0.2) 
                        : Colors.red,
                    onPressed: _toggleVideo,
                  ),
                  
                  // Audio toggle
                  _ControlButton(
                    icon: _videoService.isAudioEnabled ? Icons.mic : Icons.mic_off,
                    label: _videoService.isAudioEnabled ? 'Mic On' : 'Mic Off',
                    backgroundColor: _videoService.isAudioEnabled 
                        ? Colors.white.withOpacity(0.2) 
                        : Colors.red,
                    onPressed: _toggleAudio,
                  ),
                  
                  // End call
                  _ControlButton(
                    icon: Icons.call_end,
                    label: 'End Call',
                    backgroundColor: Colors.red,
                    onPressed: _endCall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _maxDurationTimer?.cancel();
    _videoService.dispose();
    super.dispose();
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.zero, // EXPLICITLY SET ZERO MARGIN
          child: CircleAvatar(
            backgroundColor: backgroundColor,
            radius: 28,
            child: IconButton(
              icon: Icon(icon, color: Colors.white, size: 24),
              onPressed: onPressed,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}