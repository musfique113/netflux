import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Sweeping Netflix-dark shimmer wrapper used across all loading skeletons.
class ShimmerSweep extends StatefulWidget {
  const ShimmerSweep({required this.child, super.key});

  final Widget child;

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double slide = -1.0 + _controller.value * 3.0;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(slide - 0.9, -0.2),
              end: Alignment(slide + 0.9, 0.2),
              colors: const <Color>[
                Color(0xFF1C1C20),
                Color(0xFF34343B),
                Color(0xFF1C1C20),
              ],
              stops: const <double>[0.1, 0.5, 0.9],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Basic rounded rectangle shimmer block.
class ShimmerBlock extends StatelessWidget {
  const ShimmerBlock({
    this.width,
    required this.height,
    this.radius = AppSpacing.radiusMd,
    this.animate = true,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final Widget box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF222227),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return animate ? ShimmerSweep(child: box) : box;
  }
}

/// Hero + content row skeleton for Home screens.
class ShimmerHeroSkeleton extends StatelessWidget {
  const ShimmerHeroSkeleton({this.heroHeight = 420, super.key});

  final double heroHeight;

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: heroHeight,
            width: double.infinity,
            color: const Color(0xFF1D1D22),
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerBlock(width: 90, height: 18, radius: 4, animate: false),
                SizedBox(height: AppSpacing.sm),
                ShimmerBlock(width: 240, height: 32, radius: 6, animate: false),
                SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    ShimmerBlock(
                      width: 110,
                      height: 38,
                      radius: 6,
                      animate: false,
                    ),
                    SizedBox(width: AppSpacing.md),
                    ShimmerBlock(
                      width: 110,
                      height: 38,
                      radius: 6,
                      animate: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: ShimmerBlock(
              width: 140,
              height: 20,
              radius: 4,
              animate: false,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 180,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (_, _) =>
                  const ShimmerBlock(width: 120, height: 180, animate: false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid skeleton for My List & Search screens.
class ShimmerPosterGrid extends StatelessWidget {
  const ShimmerPosterGrid({
    this.columns = 3,
    this.itemCount = 9,
    this.shrinkWrap = false,
    super.key,
  });

  final int columns;
  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: GridView.builder(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: AppSpacing.posterAspectRatio * 0.86,
        ),
        itemCount: itemCount,
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: ShimmerBlock(
                width: double.infinity,
                height: double.infinity,
                animate: false,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            ShimmerBlock(width: 90, height: 12, radius: 4, animate: false),
          ],
        ),
      ),
    );
  }
}

/// History row list skeleton.
class ShimmerHistoryList extends StatelessWidget {
  const ShimmerHistoryList({
    this.itemCount = 6,
    this.shrinkWrap = false,
    super.key,
  });

  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: ListView.separated(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, _) => const Row(
          children: <Widget>[
            ShimmerBlock(width: 112, height: 64, radius: 8, animate: false),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShimmerBlock(
                    width: 180,
                    height: 15,
                    radius: 4,
                    animate: false,
                  ),
                  SizedBox(height: 8),
                  ShimmerBlock(
                    width: 110,
                    height: 12,
                    radius: 4,
                    animate: false,
                  ),
                  SizedBox(height: 8),
                  ShimmerBlock(
                    width: double.infinity,
                    height: 4,
                    radius: 2,
                    animate: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Season chip strip skeleton.
class ShimmerSeasonsSkeleton extends StatelessWidget {
  const ShimmerSeasonsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const ShimmerBlock(width: 100, height: 20, radius: 4, animate: false),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: const <Widget>[
              ShimmerBlock(width: 72, height: 34, radius: 18, animate: false),
              SizedBox(width: AppSpacing.sm),
              ShimmerBlock(width: 72, height: 34, radius: 18, animate: false),
              SizedBox(width: AppSpacing.sm),
              ShimmerBlock(width: 72, height: 34, radius: 18, animate: false),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const ShimmerEpisodesSkeleton(count: 3, animate: false),
        ],
      ),
    );
  }
}

/// Episode list skeleton for TV shows.
class ShimmerEpisodesSkeleton extends StatelessWidget {
  const ShimmerEpisodesSkeleton({
    this.count = 4,
    this.animate = true,
    super.key,
  });

  final int count;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final Widget column = Column(
      children: List<Widget>.generate(
        count,
        (_) => const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              ShimmerBlock(width: 118, height: 68, radius: 6, animate: false),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShimmerBlock(
                      width: 170,
                      height: 15,
                      radius: 4,
                      animate: false,
                    ),
                    SizedBox(height: 8),
                    ShimmerBlock(
                      width: 120,
                      height: 12,
                      radius: 4,
                      animate: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return animate ? ShimmerSweep(child: column) : column;
  }
}

/// Account / generic card skeleton.
class ShimmerCardSkeleton extends StatelessWidget {
  const ShimmerCardSkeleton({this.height = 136, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: Container(
        height: height,
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ShimmerBlock(width: 160, height: 18, radius: 4, animate: false),
            SizedBox(height: AppSpacing.md),
            ShimmerBlock(width: 240, height: 14, radius: 4, animate: false),
            Spacer(),
            ShimmerBlock(width: 120, height: 34, radius: 6, animate: false),
          ],
        ),
      ),
    );
  }
}

/// Full-screen video player skeleton shown while opening media.
class ShimmerPlayerLoading extends StatelessWidget {
  const ShimmerPlayerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ShimmerSweep(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: <Widget>[
              const Row(
                children: <Widget>[
                  ShimmerBlock(
                    width: 38,
                    height: 38,
                    radius: 19,
                    animate: false,
                  ),
                  SizedBox(width: AppSpacing.md),
                  ShimmerBlock(
                    width: 180,
                    height: 18,
                    radius: 6,
                    animate: false,
                  ),
                  Spacer(),
                  ShimmerBlock(
                    width: 38,
                    height: 38,
                    radius: 19,
                    animate: false,
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF222227),
                  border: Border.all(color: Colors.white12, width: 1.5),
                ),
              ),
              const Spacer(),
              const ShimmerBlock(
                width: double.infinity,
                height: 6,
                radius: 3,
                animate: false,
              ),
              const SizedBox(height: AppSpacing.md),
              const Row(
                children: <Widget>[
                  ShimmerBlock(
                    width: 64,
                    height: 28,
                    radius: 14,
                    animate: false,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  ShimmerBlock(
                    width: 72,
                    height: 28,
                    radius: 14,
                    animate: false,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  ShimmerBlock(
                    width: 82,
                    height: 28,
                    radius: 14,
                    animate: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin animated buffering shimmer bar for active playback buffering.
class ShimmerBufferingStrip extends StatelessWidget {
  const ShimmerBufferingStrip({this.width = 96, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ShimmerSweep(
      child: Container(
        width: width,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
