import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/core/layout/app_breakpoints.dart';

void main() {
  group('breakpointForWidth', () {
    test('maps widths to the four breakpoints', () {
      expect(breakpointForWidth(390), AppBreakpoint.compact);
      expect(breakpointForWidth(599), AppBreakpoint.compact);
      expect(breakpointForWidth(600), AppBreakpoint.medium);
      expect(breakpointForWidth(800), AppBreakpoint.medium);
      expect(breakpointForWidth(839), AppBreakpoint.medium);
      expect(breakpointForWidth(840), AppBreakpoint.expanded);
      expect(breakpointForWidth(1199), AppBreakpoint.expanded);
      expect(breakpointForWidth(1200), AppBreakpoint.wide);
      expect(breakpointForWidth(1920), AppBreakpoint.wide);
    });
  });

  group('maxContentWidthFor', () {
    test('phone widths are unconstrained, desktop widths are capped', () {
      expect(
        maxContentWidthFor(AppBreakpoint.compact),
        double.infinity,
      );
      expect(
        maxContentWidthFor(AppBreakpoint.medium),
        double.infinity,
      );
      expect(maxContentWidthFor(AppBreakpoint.expanded), 1024);
      expect(maxContentWidthFor(AppBreakpoint.wide), 1280);
    });
  });

  group('posterColumnsFor', () {
    test('columns grow with the breakpoint', () {
      expect(posterColumnsFor(AppBreakpoint.compact), 3);
      expect(posterColumnsFor(AppBreakpoint.medium), 4);
      expect(posterColumnsFor(AppBreakpoint.expanded), 6);
      expect(posterColumnsFor(AppBreakpoint.wide), 8);
    });
  });

  group('posterWidthFor', () {
    test('phone posters stay 120 wide, desktop posters are larger', () {
      expect(posterWidthFor(AppBreakpoint.compact), 120);
      expect(posterWidthFor(AppBreakpoint.medium), 144);
      expect(posterWidthFor(AppBreakpoint.expanded), 160);
      expect(posterWidthFor(AppBreakpoint.wide), 160);
    });
  });

  group('heroHeightFor', () {
    test('hero grows with the breakpoint', () {
      expect(heroHeightFor(AppBreakpoint.compact), 420);
      expect(heroHeightFor(AppBreakpoint.medium), 460);
      expect(heroHeightFor(AppBreakpoint.expanded), 520);
      expect(heroHeightFor(AppBreakpoint.wide), 560);
    });
  });

  group('useNavRailFor', () {
    test('rail only on expanded and wide', () {
      expect(useNavRailFor(AppBreakpoint.compact), isFalse);
      expect(useNavRailFor(AppBreakpoint.medium), isFalse);
      expect(useNavRailFor(AppBreakpoint.expanded), isTrue);
      expect(useNavRailFor(AppBreakpoint.wide), isTrue);
    });
  });
}
