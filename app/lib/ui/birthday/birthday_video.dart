
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../l10n/l10n.dart';
import '../theme/theme.dart';

/// The video that came with the birthday letter, played in place.
///
/// The controller is built on the first tap, never on build: the letter's first
/// frame must not wait on a decoder, and a widget test never touches the plugin.
class BirthdayVideo extends StatefulWidget {
  const BirthdayVideo({super.key, required this.asset, required this.onFinished});

  /// Bundled asset path, e.g. `assets/birthday/wish.mp4`.
  final String asset;

  /// Called once, when the video reaches its end: the parent then forgets it.
  final VoidCallback onFinished;

  @override
  State<BirthdayVideo> createState() => _BirthdayVideoState();
}

class _BirthdayVideoState extends State<BirthdayVideo> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _finished = false;
  bool _playing = false;

  Future<void> _open() async {
    if (_controller != null || _failed) return;
    final controller = VideoPlayerController.asset(widget.asset);
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _playing = true;
      });
      controller.addListener(_onTick);
      await controller.play();
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final value = controller.value;
    // Played through: the gift is a one-time thing, so the card goes away.
    if (!_finished && value.duration > Duration.zero) {
      final end = value.duration - const Duration(milliseconds: 250);
      if (value.position >= end) {
        _finished = true;
        unawaited(_consume(controller));
        return;
      }
    }
    final playing = value.isPlaying;
    if (playing != _playing) setState(() => _playing = playing);
  }

  /// Tear the decoder down before telling the parent: the widget is about to go.
  Future<void> _consume(VideoPlayerController controller) async {
    controller.removeListener(_onTick);
    await controller.pause();
    await controller.seekTo(Duration.zero);
    if (mounted) setState(() => _controller = null);
    await controller.dispose();
    widget.onFinished();
  }

  Future<void> _toggle() async {
    final controller = _controller;
    if (controller == null) return _open();
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      if (controller.value.position >= controller.value.duration) {
        await controller.seekTo(Duration.zero);
      }
      await controller.play();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.birthdayVideoHeading,
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: controller == null
                ? _Poster(failed: _failed, onTap: _failed ? null : _open)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      VideoPlayer(controller),
                      // Tapping the picture pauses; the bar under it scrubs.
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _toggle,
                          child: AnimatedOpacity(
                            opacity: _playing ? 0 : 1,
                            duration: AppMotion.of(context, AppMotion.standard),
                            child: Container(
                              color: Colors.black26,
                              alignment: Alignment.center,
                              child: const Icon(Icons.play_arrow_rounded, size: 56, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 6,
                        child: VideoProgressIndicator(
                          controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: theme.colorScheme.primary,
                            bufferedColor: Colors.white24,
                            backgroundColor: Colors.white10,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _failed ? l10n.birthdayVideoUnavailable : l10n.birthdayVideoHint,
          style: theme.textTheme.bodySmall?.copyWith(color: DshColors.of(context).textTertiary),
        ),
      ],
    );
  }
}

/// Before the first tap: a soft plate with a play button.
class _Poster extends StatelessWidget {
  const _Poster({required this.failed, required this.onTap});

  final bool failed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.55),
              theme.colorScheme.primary.withValues(alpha: 0.18),
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Icon(
            failed ? Icons.videocam_off_outlined : Icons.play_arrow_rounded,
            size: 38,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

