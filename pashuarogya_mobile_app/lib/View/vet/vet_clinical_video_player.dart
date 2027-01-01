import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../Model/app/brand.dart';
import '../../Widgets/app_runtime_states.dart';

/// Clinical Video Player with Audio for Veterinary Examination & Procedures
class VetClinicalVideoPlayer extends StatefulWidget {
  const VetClinicalVideoPlayer({
    required this.videoAssetPath,
    this.videoFilePath,
    this.videoNetworkUrl,
    required this.videoTitle,
    required this.videoDescription,
    this.isDark = false,
    super.key,
  });

  final String videoAssetPath;
  final String? videoFilePath;
  final String? videoNetworkUrl;
  final String videoTitle;
  final String videoDescription;
  final bool isDark;

  @override
  State<VetClinicalVideoPlayer> createState() => _VetClinicalVideoPlayerState();
}

class _VetClinicalVideoPlayerState extends State<VetClinicalVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _hasNoMedia = false;
  bool _isPlaying = false;
  bool _isMuted = false;
  double _volume = 1.0;
  bool _showControls = true;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(covariant VetClinicalVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoFilePath != widget.videoFilePath ||
        oldWidget.videoAssetPath != widget.videoAssetPath ||
        oldWidget.videoNetworkUrl != widget.videoNetworkUrl) {
      _controller?.removeListener(_onControllerUpdate);
      _controller?.dispose();
      _controller = null;
      _isInitialized = false;
      _hasError = false;
      _hasNoMedia = false;
      _isPlaying = false;
      _initializePlayer();
    }
  }

  Future<void> _initializePlayer() async {
    try {
      // 1. Prefer locally recorded/uploaded clinical video file when provided
      if (widget.videoFilePath != null && widget.videoFilePath!.isNotEmpty) {
        _controller = VideoPlayerController.file(File(widget.videoFilePath!));
      } else if (widget.videoAssetPath.isNotEmpty) {
        _controller = VideoPlayerController.asset(widget.videoAssetPath);
      } else {
        if (mounted) {
          setState(() => _hasNoMedia = true);
        }
        return;
      }
      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.setVolume(_volume);

      _controller!.addListener(_onControllerUpdate);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
          _duration = _controller!.value.duration;
        });
      }
    } catch (_) {
      // 2. Fallback attempt if network url is provided
      if (widget.videoNetworkUrl != null) {
        try {
          _controller?.dispose();
          _controller = VideoPlayerController.networkUrl(
            Uri.parse(widget.videoNetworkUrl!),
          );
          await _controller!.initialize();
          _controller!.setLooping(true);
          _controller!.setVolume(_volume);
          _controller!.addListener(_onControllerUpdate);

          if (mounted) {
            setState(() {
              _isInitialized = true;
              _hasError = false;
              _duration = _controller!.value.duration;
            });
            return;
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _hasError = true;
          _isInitialized = false;
        });
      }
    }
  }

  void _onControllerUpdate() {
    if (!mounted || _controller == null) return;
    final value = _controller!.value;
    setState(() {
      _isPlaying = value.isPlaying;
      _position = value.position;
      _duration = value.duration;
    });
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
        _showControls = true;
      } else {
        _controller!.play();
        // Hide controls after 2.5 seconds
        Future.delayed(const Duration(milliseconds: 2500), () {
          final ctrl = _controller;
          if (mounted && ctrl != null && ctrl.value.isPlaying) {
            setState(() => _showControls = false);
          }
        });
      }
    });
  }

  void _toggleMute() {
    if (_controller == null || !_isInitialized) return;
    setState(() {
      _isMuted = !_isMuted;
      final targetVolume = _isMuted ? 0.0 : (_volume > 0 ? _volume : 1.0);
      _controller!.setVolume(targetVolume);
    });
  }

  void _setVolume(double val) {
    if (_controller == null || !_isInitialized) return;
    setState(() {
      _volume = val;
      _isMuted = val == 0.0;
      _controller!.setVolume(val);
    });
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: widget.isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: widget.isDark
              ? Brand.darkBorder
              : Brand.forest.withValues(alpha: 0.2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: widget.isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Frame with Controls
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
            child: Container(
              height: 220,
              width: double.infinity,
              color: Colors.black,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Video View or Loading / Fallback
                  if (_isInitialized && _controller != null)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _showControls = !_showControls),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio > 0
                              ? _controller!.value.aspectRatio
                              : 16 / 9,
                          child: VideoPlayer(_controller!),
                        ),
                      ),
                    )
                  else if (_hasError)
                    Container(
                      color: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Center(
                        child: SingleChildScrollView(
                          child: AppErrorStateView(
                            compact: true,
                            onDarkSurface: true,
                            onRetry: _initializePlayer,
                          ),
                        ),
                      ),
                    )
                  else if (_hasNoMedia)
                    const Center(
                      child: Text(
                        'No video selected',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  else
                    const AppLoadingStateView(
                      compact: true,
                      onDarkSurface: true,
                    ),

                  // Overlay Badge: Audio / HD
                  if (_isInitialized)
                    Positioned(
                      top: 10,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF86EFAC)
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              color: const Color(0xFF86EFAC),
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'CLINICAL AUDIO (HD)',
                              style: TextStyle(
                                color: Color(0xFF86EFAC),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Center Play / Pause Button Overlay
                  if (_showControls && _isInitialized)
                    GestureDetector(
                      onTap: _togglePlayPause,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 44,
                          color: Colors.white,
                        ),
                      ),
                    ),

                  // Bottom Media Controls Bar
                  if (_showControls && _isInitialized)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.85),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Scrubber Slider
                            SizedBox(
                              height: 18,
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 10,
                                  ),
                                  activeTrackColor: const Color(0xFF86EFAC),
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: const Color(0xFF86EFAC),
                                ),
                                child: Slider(
                                  value: _position.inMilliseconds
                                      .clamp(
                                        0,
                                        _duration.inMilliseconds > 0
                                            ? _duration.inMilliseconds
                                            : 1,
                                      )
                                      .toDouble(),
                                  max:
                                      (_duration.inMilliseconds > 0
                                              ? _duration.inMilliseconds
                                              : 1)
                                          .toDouble(),
                                  onChanged: (val) {
                                    _controller?.seekTo(
                                      Duration(milliseconds: val.toInt()),
                                    );
                                  },
                                ),
                              ),
                            ),

                            // Toolbar Buttons: Play/Pause, Timestamps, Mute, Volume
                            Row(
                              children: [
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    _isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  onPressed: _togglePlayPause,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    _isMuted
                                        ? Icons.volume_off_rounded
                                        : Icons.volume_up_rounded,
                                    color: _isMuted
                                        ? Colors.redAccent
                                        : const Color(0xFF86EFAC),
                                    size: 20,
                                  ),
                                  onPressed: _toggleMute,
                                  tooltip: _isMuted
                                      ? 'Unmute Audio'
                                      : 'Mute Audio',
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 60,
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 4,
                                      ),
                                      overlayShape:
                                          const RoundSliderOverlayShape(
                                            overlayRadius: 8,
                                          ),
                                      activeTrackColor: const Color(0xFF86EFAC),
                                      inactiveTrackColor: Colors.white24,
                                      thumbColor: const Color(0xFF86EFAC),
                                    ),
                                    child: Slider(
                                      value: _isMuted ? 0.0 : _volume,
                                      onChanged: _setVolume,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: const Icon(
                                    Icons.replay_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  tooltip: 'Replay from start',
                                  onPressed: () {
                                    _controller?.seekTo(Duration.zero);
                                    _controller?.play();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Video Information Details & Medical Narration Banner
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Brand.forest.withValues(
                          alpha: widget.isDark ? 0.3 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.ondemand_video_rounded,
                        color: widget.isDark
                            ? const Color(0xFF86EFAC)
                            : Brand.forest,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.videoTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: widget.isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.videoDescription,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: widget.isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
