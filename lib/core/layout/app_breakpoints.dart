enum AppBreakpoint { compact, medium, expanded, wide }

AppBreakpoint breakpointForWidth(double width) {
  if (width >= 1200) {
    return AppBreakpoint.wide;
  }
  if (width >= 840) {
    return AppBreakpoint.expanded;
  }
  if (width >= 600) {
    return AppBreakpoint.medium;
  }
  return AppBreakpoint.compact;
}

double maxContentWidthFor(AppBreakpoint breakpoint) {
  switch (breakpoint) {
    case AppBreakpoint.compact:
    case AppBreakpoint.medium:
      return double.infinity;
    case AppBreakpoint.expanded:
      return 1024;
    case AppBreakpoint.wide:
      return 1280;
  }
}

int posterColumnsFor(AppBreakpoint breakpoint) {
  switch (breakpoint) {
    case AppBreakpoint.compact:
      return 3;
    case AppBreakpoint.medium:
      return 4;
    case AppBreakpoint.expanded:
      return 6;
    case AppBreakpoint.wide:
      return 8;
  }
}

double posterWidthFor(AppBreakpoint breakpoint) {
  switch (breakpoint) {
    case AppBreakpoint.compact:
      return 120;
    case AppBreakpoint.medium:
      return 144;
    case AppBreakpoint.expanded:
    case AppBreakpoint.wide:
      return 160;
  }
}

double heroHeightFor(AppBreakpoint breakpoint) {
  switch (breakpoint) {
    case AppBreakpoint.compact:
      return 420;
    case AppBreakpoint.medium:
      return 460;
    case AppBreakpoint.expanded:
      return 520;
    case AppBreakpoint.wide:
      return 560;
  }
}

bool useNavRailFor(AppBreakpoint breakpoint) {
  return breakpoint == AppBreakpoint.expanded ||
      breakpoint == AppBreakpoint.wide;
}
