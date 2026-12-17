import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class MapMarker {
  const MapMarker({required this.position, required this.child});

  final Offset position;
  final Widget child;
}

class CampusMap extends StatefulWidget {
  const CampusMap({super.key, required this.markers, this.onTap});

  final List<MapMarker> markers;
  final ValueChanged<Offset>? onTap;

  @override
  State<CampusMap> createState() => _CampusMapState();
}

class _CampusMapState extends State<CampusMap> {
  static const double _minScale = 1;
  static const double _maxScale = 4;
  static const double _startScale = 1.5;
  static const Offset _startCenter = Offset(0.55, 0.46);

  final _controller = TransformationController();
  Size _viewport = Size.zero;

  double get _mapSide => max(_viewport.width, _viewport.height);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setView(double scale, Offset center) {
    final side = _mapSide * scale;
    final dx = (_viewport.width / 2 - center.dx * scale).clamp(
      _viewport.width - side,
      0.0,
    );
    final dy = (_viewport.height / 2 - center.dy * scale).clamp(
      _viewport.height - side,
      0.0,
    );
    _controller.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoom(double factor) {
    final scale = _controller.value.getMaxScaleOnAxis();
    final viewCenter = _controller.toScene(_viewport.center(Offset.zero));
    _setView((scale * factor).clamp(_minScale, _maxScale), viewCenter);
  }

  Widget _zoomButton(IconData icon, double factor) {
    return IconButton.filled(
      onPressed: () => _zoom(factor),
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.onPrimary,
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.divider),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        if (viewport != _viewport) {
          _viewport = viewport;
          _setView(_startScale, _startCenter * _mapSide);
        }
        final side = _mapSide;

        return ClipRect(
          child: Stack(
            children: [
              InteractiveViewer(
                transformationController: _controller,
                constrained: false,
                minScale: _minScale,
                maxScale: _maxScale,
                child: GestureDetector(
                  onTapUp: widget.onTap == null
                      ? null
                      : (details) => widget.onTap!(
                          Offset(
                            (details.localPosition.dx / side).clamp(0, 1),
                            (details.localPosition.dy / side).clamp(0, 1),
                          ),
                        ),
                  child: SizedBox.square(
                    dimension: side,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/campus_map.webp',
                            fit: BoxFit.fill,
                          ),
                        ),
                        for (final marker in widget.markers)
                          Positioned(
                            left: marker.position.dx * side,
                            top: marker.position.dy * side,
                            child: FractionalTranslation(
                              translation: const Offset(-0.5, -0.5),
                              child: ListenableBuilder(
                                listenable: _controller,
                                builder: (context, child) => Transform.scale(
                                  scale:
                                      1 / _controller.value.getMaxScaleOnAxis(),
                                  child: child,
                                ),
                                child: marker.child,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Zoom
              Positioned(
                right: AppSpacing.small,
                bottom: AppSpacing.small,
                child: Column(
                  children: [
                    _zoomButton(Icons.add, 1.5),
                    _zoomButton(Icons.remove, 1 / 1.5),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
