import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/study_spot.dart';
import '../spot_style.dart';
import '../theme.dart';
import 'campus_map_art.dart';

const _pinSize = 44.0;
const _maxZoom = 3.0;

class CampusMap extends StatefulWidget {
  const CampusMap({
    super.key,
    required this.spots,
    this.selectedId,
    this.onSelect,
    this.onBackgroundTap,
    this.onOpen,
    this.onMapTap,
    this.onToggleReference,
    this.showReference = false,
    this.draftFraction,
    this.resetToken,
  });

  final List<StudySpot> spots;
  final String? selectedId;
  final ValueChanged<StudySpot>? onSelect;
  final VoidCallback? onBackgroundTap;
  final VoidCallback? onOpen;
  final ValueChanged<Offset>? onMapTap;
  final VoidCallback? onToggleReference;
  final bool showReference;
  final Offset? draftFraction;
  final Object? resetToken;

  @override
  State<CampusMap> createState() => _CampusMapState();
}

class _CampusMapState extends State<CampusMap> {
  final _camera = TransformationController();

  @override
  void didUpdateWidget(CampusMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetToken != oldWidget.resetToken) {
      _camera.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _zoom(Size size, double factor) {
    final scale = (_camera.value.getMaxScaleOnAxis() * factor).clamp(
      1.0,
      _maxZoom,
    );
    final center = size.center(Offset.zero);
    final anchor = _camera.toScene(center);
    // Keep the point under the center fixed while staying inside the diagram.
    final x = (center.dx - anchor.dx * scale).clamp(
      size.width * (1 - scale),
      0.0,
    );
    final y = (center.dy - anchor.dy * scale).clamp(
      size.height * (1 - scale),
      0.0,
    );
    _camera.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(x, y, 0);
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.onOpen != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final usableWidth = math.max(1.0, size.width - (preview ? 42 : 64));
          final usableHeight = math.max(1.0, size.height - (preview ? 54 : 66));
          final plot = Rect.fromCenter(
            center: size.center(Offset.zero),
            width: math.min(usableWidth, usableHeight * 2),
            height: math.min(usableHeight, usableWidth * 1.42),
          );
          Offset point(double x, double y) =>
              Offset(plot.left + x * plot.width, plot.top + y * plot.height);

          void handleTap(TapUpDetails details) {
            FocusManager.instance.primaryFocus?.unfocus();
            // This detector lives inside the transformed scene, so its local
            // coordinates already line up with the artwork and saved pins.
            final location = details.localPosition;
            if (widget.onMapTap case final onMapTap?) {
              onMapTap(
                Offset(
                  ((location.dx - plot.left) / plot.width).clamp(0.0, 1.0),
                  ((location.dy - plot.top) / plot.height).clamp(0.0, 1.0),
                ),
              );
            } else {
              (widget.onOpen ?? widget.onBackgroundTap)?.call();
            }
          }

          final scene = Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: handleTap,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: CampusMapArt(plot: plot, showLabels: !preview),
                  ),
                ),
              ),
              if (widget.showReference)
                _marker(
                  point(0.5, 0.52),
                  const Tooltip(
                    message: 'Campus reference point',
                    child: Icon(Icons.adjust_rounded, color: Color(0xFF2264C4)),
                  ),
                  passive: true,
                ),
              for (final spot in widget.spots)
                if (spot.id != widget.selectedId)
                  _spotMarker(spot, point(spot.mapX, spot.mapY)),
              for (final spot in widget.spots)
                if (spot.id == widget.selectedId)
                  _spotMarker(spot, point(spot.mapX, spot.mapY)),
              if (widget.draftFraction case final draft?)
                _marker(
                  point(draft.dx, draft.dy),
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.coralDeep,
                    size: 36,
                    semanticLabel: 'New spot pin',
                  ),
                  passive: true,
                ),
            ],
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              if (preview)
                scene
              else
                InteractiveViewer(
                  transformationController: _camera,
                  minScale: 1,
                  maxScale: _maxZoom,
                  trackpadScrollCausesScale: true,
                  child: scene,
                ),
              if (preview)
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: FilledButton.icon(
                    onPressed: widget.onOpen,
                    style: FilledButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      backgroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Explore map'),
                  ),
                )
              else if (size.height >= 106)
                Positioned(
                  top: 8,
                  right: 8,
                  child: _MapControls(
                    horizontal: size.height < 205,
                    controller: _camera,
                    onZoomIn: () => _zoom(size, 1.35),
                    onZoomOut: () => _zoom(size, 1 / 1.35),
                    onReset: () => _camera.value = Matrix4.identity(),
                    onToggleReference: widget.onToggleReference,
                    showReference: widget.showReference,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _spotMarker(StudySpot spot, Offset position) {
    final onSelect = widget.onSelect;
    return _marker(
      position,
      _MapPin(
        spot: spot,
        selected: spot.id == widget.selectedId,
        onTap:
            onSelect == null
                ? null
                : () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  onSelect(spot);
                },
      ),
      passive: onSelect == null,
    );
  }

  Widget _marker(Offset position, Widget child, {required bool passive}) {
    return Positioned(
      left: position.dx - _pinSize / 2,
      top: position.dy - _pinSize / 2,
      width: _pinSize,
      height: _pinSize,
      child: IgnorePointer(
        ignoring: passive,
        child: ValueListenableBuilder<Matrix4>(
          valueListenable: _camera,
          child: child,
          builder:
              (context, matrix, child) => Transform.scale(
                scale: 1 / matrix.getMaxScaleOnAxis(),
                child: child,
              ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.spot, required this.selected, this.onTap});

  final StudySpot spot;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pin = Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : const Color(0xFFD7DED4),
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33203341),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: selected ? 39 : 32,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(
                categoryIcon(spot.category),
                size: selected ? 20 : 16,
                color: selected ? Colors.white : AppColors.navy,
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: statusColor(spot.status),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return ExcludeSemantics(child: pin);
    return Semantics(
      button: true,
      selected: selected,
      label: '${spot.name}, ${statusLabel(spot)}',
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: spot.name,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey('map-pin-${spot.id}'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: pin,
          ),
        ),
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  const _MapControls({
    required this.horizontal,
    required this.controller,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
    required this.onToggleReference,
    required this.showReference,
  });

  final bool horizontal;
  final TransformationController controller;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;
  final VoidCallback? onToggleReference;
  final bool showReference;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x331B2A4A),
      borderRadius: BorderRadius.circular(16),
      child: ValueListenableBuilder<Matrix4>(
        valueListenable: controller,
        builder: (context, matrix, _) {
          final zoom = matrix.getMaxScaleOnAxis();
          return Flex(
            direction: horizontal ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Zoom in',
                icon: const Icon(Icons.add_rounded),
                onPressed: zoom < _maxZoom ? onZoomIn : null,
              ),
              IconButton(
                tooltip: 'Zoom out',
                icon: const Icon(Icons.remove_rounded),
                onPressed: zoom > 1 ? onZoomOut : null,
              ),
              IconButton(
                tooltip: 'Reset map view',
                icon: const Icon(Icons.center_focus_strong_rounded, size: 20),
                onPressed: onReset,
              ),
              if (onToggleReference != null)
                IconButton(
                  tooltip:
                      showReference
                          ? 'Hide campus reference'
                          : 'Show campus reference',
                  isSelected: showReference,
                  icon: const Icon(Icons.my_location_outlined, size: 20),
                  selectedIcon: const Icon(
                    Icons.my_location_rounded,
                    size: 20,
                    color: Color(0xFF2264C4),
                  ),
                  onPressed: onToggleReference,
                ),
            ],
          );
        },
      ),
    );
  }
}
