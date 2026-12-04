import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    required this.itemCount,
    required this.itemBuilder,
    required this.height,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double height;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void didUpdateWidget(covariant FeaturedCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.itemCount) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _controller.animateToPage(
      (index + widget.itemCount) % widget.itemCount,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            key: const ValueKey<String>('featured-carousel'),
            controller: _controller,
            itemCount: widget.itemCount,
            onPageChanged: (int value) => setState(() => _index = value),
            itemBuilder: widget.itemBuilder,
          ),
        ),
        if (widget.itemCount > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                tooltip: 'Previous featured video',
                onPressed: () => _goTo(_index - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  '${_index + 1} / ${widget.itemCount}',
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              ),
              IconButton(
                tooltip: 'Next featured video',
                onPressed: () => _goTo(_index + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}
