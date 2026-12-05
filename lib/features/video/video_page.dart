import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/soft_card.dart';

class LocalVideoPage extends StatefulWidget {
  const LocalVideoPage({
    super.key,
    required this.title,
    required this.author,
    required this.filePath,
  });

  final String title;
  final String author;
  final String filePath;

  @override
  State<LocalVideoPage> createState() => _LocalVideoPageState();
}

class _LocalVideoPageState extends State<LocalVideoPage>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;
  bool _showControls = true;
  bool _fullscreen = false;
  double? _dragValue;
  double _speed = 1;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.night,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final file = File(widget.filePath);
      if (!await file.exists()) {
        throw const FileSystemException('这个短片已经不在原来的位置了');
      }
      final controller = VideoPlayerController.file(file);
      _controller = controller;
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(1);
      await controller.play();
      if (!mounted) return;
      setState(() => _loading = false);
      _scheduleHide();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _messageFor(error);
      });
    }
  }

  String _messageFor(Object error) {
    if (error is FileSystemException) {
      return '找不到这段本地短片。\n你可以回到详情页重新绑定。';
    }
    return '这段短片暂时无法播放。\n请确认它是常见的 MP4 / WebM 格式。';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _controller?.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _controller?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlay);
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    if (_controller?.value.isPlaying != true) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _controller?.value.isPlaying == true) {
        setState(() => _showControls = false);
      }
    });
  }

  void _revealControls() {
    setState(() => _showControls = true);
    _scheduleHide();
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _scheduleHide();
    } else {
      _hideTimer?.cancel();
    }
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final value = controller.value;
    final isEnd = value.duration > Duration.zero &&
        value.position >= value.duration - const Duration(milliseconds: 200);

    if (value.isPlaying) {
      await controller.pause();
    } else {
      if (isEnd) {
        await controller.seekTo(Duration.zero);
      }
      await controller.play();
    }
    if (!mounted) return;
    _revealControls();
  }

  Future<void> _seekRelative(int seconds) async {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    final target = value.position + Duration(seconds: seconds);
    final clamped = target < Duration.zero
        ? Duration.zero
        : target > value.duration
            ? value.duration
            : target;
    await controller.seekTo(clamped);
    if (mounted) _revealControls();
  }

  Future<void> _toggleFullscreen() async {
    final next = !_fullscreen;
    setState(() => _fullscreen = next);
    if (next) {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    if (mounted) _revealControls();
  }

  Future<void> _showSpeedSheet() async {
    final controller = _controller;
    if (controller == null) return;
    _hideTimer?.cancel();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            color: Color(0xFF26202F),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 34,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '播放速度',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                for (final value in const [0.75, 1.0, 1.25, 1.5, 2.0])
                  ListTile(
                    title: Text(
                      '${value.toStringAsFixed(2)}×',
                      style: TextStyle(
                        color: value == _speed
                            ? const Color(0xFFD4C5EC)
                            : Colors.white70,
                        fontWeight: value == _speed
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    trailing: value == _speed
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Color(0xFFD4C5EC),
                          )
                        : null,
                    onTap: () {
                      controller.setPlaybackSpeed(value);
                      setState(() => _speed = value);
                      Navigator.of(context).pop();
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
    if (mounted) _revealControls();
  }

  Future<void> _back() async {
    if (_fullscreen) {
      await _toggleFullscreen();
      return;
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.night,
      body: _error != null
          ? _VideoError(
              title: widget.title,
              message: _error!,
              onBack: _back,
            )
          : _loading || controller == null
              ? _VideoLoading(title: widget.title, onBack: _back)
              : ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (context, value, child) {
                    if (value.hasError) {
                      return _VideoError(
                        title: widget.title,
                        message: '短片播放时遇到了问题。',
                        onBack: _back,
                      );
                    }
                    return _buildPlayer(controller, value);
                  },
                ),
    );
  }

  Widget _buildPlayer(
    VideoPlayerController controller,
    VideoPlayerValue value,
  ) {
    final duration = value.duration;
    final position = _dragValue == null
        ? value.position
        : Duration(milliseconds: _dragValue!.round());
    final max = duration.inMilliseconds <= 0
        ? 1.0
        : duration.inMilliseconds.toDouble();
    final sliderValue =
        position.inMilliseconds.clamp(0, max.toInt()).toDouble();
    final isEnd = duration > Duration.zero &&
        value.position >= duration - const Duration(milliseconds: 200);

    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        color: AppColors.night,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio:
                    value.aspectRatio > 0 ? value.aspectRatio : 16 / 9,
                child: VideoPlayer(controller),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.72),
                          Colors.black.withOpacity(0),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 16, 26),
                        child: Row(
                          children: [
                            GlassIconButton(
                              icon: Icons.arrow_back_rounded,
                              label: '返回',
                              dark: true,
                              size: 38,
                              iconSize: 18,
                              onTap: _back,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.author} · 本地短片',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.12),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 10,
                                    color: Colors.white60,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '离线',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: !_showControls,
              child: AnimatedOpacity(
                opacity: _showControls ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RoundControl(
                        icon: Icons.replay_10_rounded,
                        size: 46,
                        iconSize: 21,
                        onTap: () => _seekRelative(-10),
                      ),
                      const SizedBox(width: 24),
                      _RoundControl(
                        icon: isEnd
                            ? Icons.replay_rounded
                            : value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                        size: 70,
                        iconSize: 34,
                        emphasized: true,
                        onTap: _togglePlay,
                      ),
                      const SizedBox(width: 24),
                      _RoundControl(
                        icon: Icons.forward_10_rounded,
                        size: 46,
                        iconSize: 21,
                        onTap: () => _seekRelative(10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.80),
                          Colors.black.withOpacity(0),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 28, 12, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: const Color(0xFFCBB8E3),
                                inactiveTrackColor: Colors.white24,
                                thumbColor: Colors.white,
                                overlayColor:
                                    const Color(0x33CBB8E3),
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                              ),
                              child: Slider(
                                value: sliderValue,
                                max: max,
                                onChanged: (value) {
                                  setState(() => _dragValue = value);
                                  _revealControls();
                                },
                                onChangeEnd: (value) async {
                                  await controller.seekTo(
                                    Duration(milliseconds: value.round()),
                                  );
                                  if (mounted) {
                                    setState(() => _dragValue = null);
                                    _revealControls();
                                  }
                                },
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  Text(
                                    '${formatDuration(position)}  /  ${formatDuration(duration)}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white70,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: _showSpeedSheet,
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white70,
                                      minimumSize: const Size(0, 34),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 10,
                                      ),
                                    ),
                                    child: Text('${_speed.toStringAsFixed(2)}×'),
                                  ),
                                  IconButton(
                                    onPressed: _toggleFullscreen,
                                    icon: Icon(
                                      _fullscreen
                                          ? Icons.fullscreen_exit_rounded
                                          : Icons.fullscreen_rounded,
                                      size: 21,
                                      color: Colors.white70,
                                    ),
                                    tooltip: _fullscreen ? '退出全屏' : '全屏',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: emphasized
              ? Colors.white.withOpacity(0.16)
              : Colors.black.withOpacity(0.30),
          border: Border.all(
            color: Colors.white.withOpacity(emphasized ? 0.26 : 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}

class _VideoLoading extends StatelessWidget {
  const _VideoLoading({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [Color(0xFF30283A), AppColors.night],
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GlassIconButton(
                icon: Icons.arrow_back_rounded,
                label: '返回',
                dark: true,
                size: 38,
                iconSize: 18,
                onTap: onBack,
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFFCBB8E3)),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '正在打开《$title》的短片…',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError({
    required this.title,
    required this.message,
    required this.onBack,
  });

  final String title;
  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [Color(0xFF30283A), AppColors.night],
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GlassIconButton(
                icon: Icons.arrow_back_rounded,
                label: '返回',
                dark: true,
                size: 38,
                iconSize: 18,
                onTap: onBack,
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.videocam_off_outlined,
                  size: 38,
                  color: Color(0xFFCBB8E3),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 22),
                OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                  ),
                  child: const Text('回到书籍'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
