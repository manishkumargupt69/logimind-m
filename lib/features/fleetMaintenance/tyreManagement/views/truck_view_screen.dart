import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/tyre_management_controller.dart';

class TruckVisualization extends StatelessWidget {
  final List<AxleInfo> axles;
  final List<TyreSlot> stepneyTyres;
  final TyreManagementController controller;
  final Function(TyreSlot) onTyreTap;

  const TruckVisualization({
    super.key,
    required this.axles,
    required this.stepneyTyres,
    required this.controller,
    required this.onTyreTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canvasBg = isDark
        ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
        : Colors.black.withValues(alpha: 0.04);

    return Container(
      decoration: BoxDecoration(
        color: canvasBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: IndustrialTruckPainter(axleCount: axles.length),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Column(
              children: [
                const SizedBox(height: 120),
                ...axles.map((axle) => _buildAxleRow(context, axle)),
                if (stepneyTyres.isNotEmpty) 
                  _buildStepneySection(context, stepneyTyres),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAxleRow(BuildContext context, AxleInfo axle) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeBg = isDark ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.surface;
    final badgeBorder = isDark ? theme.colorScheme.outlineVariant : theme.colorScheme.outline;
    final badgeText = theme.colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: badgeBorder, width: 0.5),
            ),
            child: Text(
              axle.label.toUpperCase(),
              style: TextStyle(
                color: badgeText,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 8,
                color: const Color(0xFF1B1B1B),
              ),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: axle.leftTyres.map((slot) => _buildTyreButton(context, slot)).toList(),
                    ),
                  ),
                  const SizedBox(width: 92),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: axle.rightTyres.map((slot) => _buildTyreButton(context, slot)).toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTyreButton(BuildContext context, TyreSlot slot) {
    final bool isEmpty = slot.isEmpty;
    final String tyreNum = slot.currentTyre?.tyreNumber ?? '';
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    
    return Obx(() {
      final bool isSelected = controller.selectedSlots.any((s) {
        final sKey = s.slotKey;
        final targetKey = slot.slotKey;
        if (sKey.isNotEmpty && targetKey.isNotEmpty) {
          return sKey == targetKey;
        }
        return s == slot;
      });
      
      return GestureDetector(
        onTap: () => onTyreTap(slot),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 48,
          height: 95,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            // Solid background for empty, gradient for tyre
            color: isEmpty ? (isSelected ? primaryColor.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.6)) : null,
            gradient: !isEmpty ? const LinearGradient(
              colors: [Color(0xFF121212), Color(0xDA353535), Color(0xFF121212)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ) : null,
            // Solid primary border when selected
            border: Border.all(
              color: isSelected ? primaryColor : (isEmpty ? Colors.grey.withValues(alpha: 0.8) : const Color(0xFF333333)),
              width: isSelected ? 2.5 : 1.5,
            ),
            // Primary glow when selected
            boxShadow: isSelected ? [
              BoxShadow(color: primaryColor.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 1)
            ] : (!isEmpty ? [
              BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 6, offset: const Offset(2, 4))
            ] : null),
          ),
          child: Stack(
            children: [
              // Light primary selection overlay
              if (isSelected)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              // Tyre treads for occupied tyres
              if (!isEmpty)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.05,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(8, (_) => const Divider(color: Colors.white, thickness: 1.5, height: 1)),
                    ),
                  ),
                ),
              // Main content
              Center(
                child: isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isSelected ? Icons.check_circle : Icons.add_circle, color: Colors.white, size: 22), 
                          const SizedBox(height: 4),
                          Text(
                            slot.position.wheelPosition?.codeValue ?? '',
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                        ],
                      )
                    : RotatedBox(
                        quarterTurns: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Text(
                              tyreNum,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12, 
                                fontWeight: FontWeight.w900, 
                                letterSpacing: 0.8,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
              ),
              // Selection Checkmark Icon (Top Right)
              if (isSelected)
                const Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(Icons.check_circle, color: Colors.white, size: 14),
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStepneySection(BuildContext context, List<TyreSlot> stepneys) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeBg = isDark ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.surface;
    final badgeBorder = isDark ? theme.colorScheme.outlineVariant : theme.colorScheme.outline;
    final badgeText = theme.colorScheme.onSurface;

    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: badgeBorder, width: 0.5),
          ),
          child: Text(
            'spare_tyres_stepney'.tr,
            style: TextStyle(
              color: badgeText,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 20,
          children: stepneys.map((slot) => _buildTyreButton(context, slot)).toList(),
        ),
      ],
    );
  }
}

class IndustrialTruckPainter extends CustomPainter {
  final int axleCount;

  IndustrialTruckPainter({required this.axleCount});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    const double topY = 10.0;
    const double cabW = 128.0;
    const double cabH = 148.0;
    const double chamfer = 26.0;

    final shadowPath = _chamferedRect(centerX, topY + 6, cabW, cabH, chamfer);
    canvas.drawPath(shadowPath, Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));

    final bodyPath = _chamferedRect(centerX, topY, cabW, cabH, chamfer);
    final bodyGradient = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF5252), Color(0xFFE53935), Color(0xFFB71C1C)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(centerX - cabW, topY, cabW * 2, cabH));
    canvas.drawPath(bodyPath, bodyGradient);

    canvas.drawRect(
        Rect.fromLTWH(centerX - 3, topY + chamfer, 6, cabH - chamfer * 1.4),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12));
    canvas.drawPath(bodyPath, Paint()
      ..color = Colors.black45
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4);

    final visorRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 58, topY - 6, 116, 16),
        const Radius.circular(8));
    canvas.drawRRect(visorRect, Paint()
      ..shader = const LinearGradient(
          colors: [Color(0xFF424242), Color(0xFF212121)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter).createShader(visorRect.outerRect));
    canvas.drawRRect(visorRect, Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);

    final lightPaint = Paint()
      ..color = const Color(0xFFFFD98A);
    final lightGlow = Paint()
      ..color = const Color(0xFFFFD98A).withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    for (final p in [
      Offset(centerX - 62, topY + 2),
      Offset(centerX + 62, topY + 2)
    ]) {
      canvas.drawCircle(p, 8, lightGlow);
      canvas.drawOval(
          Rect.fromCenter(center: p, width: 22, height: 8), lightPaint);
      canvas.drawOval(Rect.fromCenter(center: p, width: 22, height: 8), Paint()
        ..color = Colors.black45
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8);
    }

    final glassTop = topY + chamfer + 14;
    final windshield = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 92, glassTop, 184, 46),
        const Radius.circular(6));
    canvas.drawRRect(windshield, Paint()
      ..shader = const LinearGradient(
          colors: [Color(0xFF0B1220), Color(0xFF1B2C42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight).createShader(windshield.outerRect));
    canvas.drawLine(
        Offset(centerX, glassTop + 4), Offset(centerX, glassTop + 42), Paint()
      ..color = Colors.black87
      ..strokeWidth = 2);

    final hatch = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 20, glassTop + 56, 40, 26),
        const Radius.circular(4));
    canvas.drawRRect(hatch, Paint()
      ..color = const Color(0xFF2C3036));
    canvas.drawCircle(Offset(centerX, glassTop + 69), 2.2, Paint()
      ..color = const Color(0xFF9AA1AB));

    _drawMirror(canvas, Offset(centerX - cabW + 10, glassTop - 2), left: true);
    _drawMirror(canvas, Offset(centerX + cabW - 10, glassTop - 2), left: false);

    final railPaint = Paint()
      ..color = const Color(0xFF2E2E2E);
    const railWidth = 14.0;
    const railSpacing = 32.0;
    final double chassisTop = topY + cabH;
    canvas.drawRect(Rect.fromLTWH(
        centerX - railSpacing - railWidth, chassisTop, railWidth,
        size.height - chassisTop), railPaint);
    canvas.drawRect(Rect.fromLTWH(
        centerX + railSpacing, chassisTop, railWidth, size.height - chassisTop),
        railPaint);
  }

  void _drawMirror(Canvas canvas, Offset anchor, {required bool left}) {
    final dir = left ? -1.0 : 1.0;
    final stalkEnd = Offset(anchor.dx + dir * 22, anchor.dy);
    canvas.drawLine(anchor, stalkEnd, Paint()
      ..color = const Color(0xFF2B2E33)
      ..strokeWidth = 3);
    final mirrorRect = RRect.fromRectAndRadius(Rect.fromCenter(
        center: Offset(stalkEnd.dx + dir * 10, stalkEnd.dy),
        width: 18,
        height: 32), const Radius.circular(4));
    canvas.drawRRect(mirrorRect, Paint()
      ..shader = const LinearGradient(
          colors: [Color(0xFF4A5760), Color(0xFF14181B)]).createShader(
          mirrorRect.outerRect));
  }

  Path _chamferedRect(double cx, double top, double halfWidth, double height,
      double chamfer) {
    final left = cx - halfWidth;
    final right = cx + halfWidth;
    final bottom = top + height;
    return Path()
      ..moveTo(left + chamfer, top)
      ..lineTo(right - chamfer, top)..lineTo(right, top + chamfer)..lineTo(
          right, bottom - chamfer)..lineTo(right - chamfer, bottom)..lineTo(
          left + chamfer, bottom)..lineTo(left, bottom - chamfer)..lineTo(
          left, top + chamfer)
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
