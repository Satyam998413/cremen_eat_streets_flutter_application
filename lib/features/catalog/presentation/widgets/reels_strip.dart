import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/models/reel.dart';
import '../../../../core/theme/app_theme.dart';

/// Instagram / Facebook-style horizontal Reels strip.
/// Collapses to zero height when `reels` is empty.
class ReelsStrip extends StatelessWidget {
  const ReelsStrip({super.key, required this.reels});

  final List<ReelModel> reels;

  @override
  Widget build(BuildContext context) {
    if (reels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fresh Kitchen Reels',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              'Latest first',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final reel = reels[idx];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReelPlayerScreen(
                      reels: reels,
                      initialIndex: idx,
                    ),
                  ),
                ),
                child: Container(
                  width: 120,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryLight, AppColors.accentGold],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15.5),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (reel.thumbnailUrl != null)
                          CachedNetworkImage(
                            imageUrl: reel.thumbnailUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _reelFallbackBg(),
                          )
                        else
                          _reelFallbackBg(),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.15),
                                Colors.black.withValues(alpha: 0.78),
                              ],
                            ),
                          ),
                        ),
                        if (idx == 0)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'NEW',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Text(
                            reel.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _reelFallbackBg() {
    return Container(
      color: AppColors.espresso,
      alignment: Alignment.center,
      child: Icon(
        Icons.movie_creation_rounded,
        color: AppColors.accentGold.withValues(alpha: 0.4),
        size: 34,
      ),
    );
  }
}

class ReelPlayerScreen extends StatefulWidget {
  const ReelPlayerScreen({
    super.key,
    required this.reels,
    required this.initialIndex,
  });

  final List<ReelModel> reels;
  final int initialIndex;

  @override
  State<ReelPlayerScreen> createState() => _ReelPlayerScreenState();
}

class _ReelPlayerScreenState extends State<ReelPlayerScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.reels.length,
        onPageChanged: (idx) => setState(() => _currentIndex = idx),
        itemBuilder: (context, idx) => _SingleReelPage(
          reel: widget.reels[idx],
          isActive: idx == _currentIndex,
        ),
      ),
    );
  }
}

class _SingleReelPage extends StatefulWidget {
  const _SingleReelPage({required this.reel, required this.isActive});

  final ReelModel reel;
  final bool isActive;

  @override
  State<_SingleReelPage> createState() => _SingleReelPageState();
}

class _SingleReelPageState extends State<_SingleReelPage> {
  VideoPlayerController? _controller;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final ctrl = VideoPlayerController.networkUrl(
      Uri.parse(widget.reel.videoUrl),
    );
    _controller = ctrl;
    await ctrl.initialize();
    await ctrl.setLooping(true);
    if (widget.isActive && mounted) {
      await ctrl.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant _SingleReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (widget.isActive) {
      ctrl.play();
    } else {
      ctrl.pause();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final initialized = ctrl != null && ctrl.value.isInitialized;

    return GestureDetector(
      onTap: () {
        if (!initialized) return;
        setState(() {
          ctrl.value.isPlaying ? ctrl.pause() : ctrl.play();
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (initialized)
            Center(
              child: AspectRatio(
                aspectRatio: ctrl.value.aspectRatio,
                child: VideoPlayer(ctrl),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (!initialized) return;
                          setState(() {
                            _muted = !_muted;
                            ctrl.setVolume(_muted ? 0 : 1);
                          });
                        },
                        icon: Icon(
                          _muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    widget.reel.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.reel.caption != null &&
                      widget.reel.caption!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.reel.caption!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
