import 'package:material_ui/material_ui.dart';

/// Standard Material 3 window size classes for Cleana's responsive layouts.
enum DeviceSize {
  /// Smartphones (`width < 600`).
  mobile,

  /// Tablets and compact landscape windows (`600 <= width < 1024`).
  tablet,

  /// Laptops and desktop monitors (`width >= 1024`).
  desktop,
}

/// Shared breakpoints and layout helpers across smartphone, tablet, and laptop viewports.
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  static DeviceSize fromWidth(double width) {
    if (width >= desktop) return DeviceSize.desktop;
    if (width >= tablet) return DeviceSize.tablet;
    return DeviceSize.mobile;
  }
}

/// Convenience getters on [BuildContext] for responsive layout decisions.
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  DeviceSize get deviceSize => ResponsiveBreakpoints.fromWidth(screenWidth);

  bool get isMobile => deviceSize == DeviceSize.mobile;

  bool get isTablet => deviceSize == DeviceSize.tablet;

  bool get isDesktop => deviceSize == DeviceSize.desktop;

  bool get isTabletOrLarger => !isMobile;

  /// Comfortable horizontal page padding scaled by viewport size.
  double get responsivePadding => switch (deviceSize) {
        DeviceSize.mobile => 16,
        DeviceSize.tablet => 24,
        DeviceSize.desktop => 32,
      };

  /// Recommended max content width for primary workspace screens.
  double get workspaceMaxWidth => switch (deviceSize) {
        DeviceSize.mobile => double.infinity,
        DeviceSize.tablet => 920,
        DeviceSize.desktop => 1240,
      };

  /// Choose column counts cleanly for mobile, tablet, and laptop viewports.
  int gridColumns({int mobile = 1, int tablet = 2, int desktop = 3}) {
    return switch (deviceSize) {
      DeviceSize.mobile => mobile,
      DeviceSize.tablet => tablet,
      DeviceSize.desktop => desktop,
    };
  }
}

/// Centers content with a viewport-aware maximum width.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double? maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? context.workspaceMaxWidth,
        ),
        child: child,
      ),
    );
  }
}

/// Lays out [children] in evenly sized responsive rows without fixed-height clipping.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = 12,
    this.runSpacing = 12,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final int columns;
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final safeColumns = columns < 1 ? 1 : columns;
    if (safeColumns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: runSpacing),
            children[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += safeColumns) {
      final rowChildren = <Widget>[];
      for (var col = 0; col < safeColumns; col++) {
        if (col > 0) rowChildren.add(SizedBox(width: spacing));
        final index = start + col;
        rowChildren.add(
          Expanded(
            child: index < children.length
                ? children[index]
                : const SizedBox.shrink(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: runSpacing));
      rows.add(
        Row(
          crossAxisAlignment: crossAxisAlignment,
          children: rowChildren,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
