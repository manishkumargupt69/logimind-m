import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripGhuScannerSheet extends StatefulWidget {
  final TripRouteSegmentItem segment;
  final TripExecutionDetailController controller;

  const TripGhuScannerSheet({
    super.key,
    required this.segment,
    required this.controller,
  });

  static Future<void> show({
    required BuildContext context,
    required TripRouteSegmentItem segment,
    required TripExecutionDetailController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TripGhuScannerSheet(
        segment: segment,
        controller: controller,
      ),
    );
  }

  @override
  State<TripGhuScannerSheet> createState() => _TripGhuScannerSheetState();
}

class _TripGhuScannerSheetState extends State<TripGhuScannerSheet> {
  late final MobileScannerController _scannerController;
  final TextEditingController _manualInputController = TextEditingController();
  final Set<String> _recentlyScanned = {};
  DateTime _lastScanTime = DateTime.now();
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _manualInputController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isClosing) return;
    final now = DateTime.now();
    if (now.difference(_lastScanTime).inMilliseconds < 800) {
      return;
    }

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawVal = barcodes.first.rawValue?.trim();
    if (rawVal == null || rawVal.isEmpty) return;

    if (_recentlyScanned.contains(rawVal)) {
      return;
    }

    _lastScanTime = now;
    _handleCodeScanned(rawVal);
  }

  void _handleCodeScanned(String code) {
    if (_isClosing) return;

    // Haptic vibration feedback to confirm code detection
    HapticFeedback.vibrate();

    final matched = widget.controller.scanByBarcode(code);
    if (matched) {
      SystemSound.play(SystemSoundType.click);

      _recentlyScanned.add(code);
      setState(() {});

      _checkAllScannedAndAutoClose();
    }
  }

  void _checkAllScannedAndAutoClose() {
    if (_isClosing || !mounted) return;
    final allGhus = widget.segment.ghuItems;
    final isAllComplete = allGhus.isNotEmpty && allGhus.every((g) => widget.controller.isGhuScanned(g));
    if (isAllComplete) {
      _isClosing = true;
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  void _onManualSubmit() {
    final code = _manualInputController.text.trim();
    if (code.isEmpty) return;
    _handleCodeScanned(code);
    _manualInputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, size: 22),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan GHU Barcode / QR',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 2),
              Text(
                'Point camera at GHU label to verify unit',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          actions: [
            ValueListenableBuilder(
              valueListenable: _scannerController,
              builder: (context, state, child) {
                final torchState = state.torchState;
                return IconButton(
                  icon: Icon(
                    torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                    color: torchState == TorchState.on ? Colors.amber : Colors.white70,
                    size: 20,
                  ),
                  onPressed: () => _scannerController.toggleTorch(),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white70, size: 20),
              onPressed: () => _scannerController.switchCamera(),
            ),
          ],
        ),
        body: Column(
          children: [
            // Camera scanner viewport
            Expanded(
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: _onDetect,
                  ),
                  // Reticle Overlay
                  Center(
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF10B981), width: 2.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  // Instruction banner
                  Positioned(
                    top: 16,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner_rounded, size: 16, color: Color(0xFF34D399)),
                          SizedBox(width: 8),
                          Text(
                            'Align barcode inside the green square',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom control & status panel
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              color: const Color(0xFF1E293B),
              child: Obx(() {
                final allGhus = widget.segment.ghuItems;
                final scannedCount = allGhus.where((g) => widget.controller.isGhuScanned(g)).length;
                final totalCount = allGhus.length;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'SCANNER ACTIVE',
                              style: TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Verified: $scannedCount / $totalCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Manual code input row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF334155)),
                            ),
                            child: TextField(
                              controller: _manualInputController,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              decoration: const InputDecoration(
                                hintText: 'Enter GHU # or Barcode manually',
                                hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 11),
                              ),
                              onSubmitted: (_) => _onManualSubmit(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _onManualSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: const Text('Scan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Done Button
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF475569)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Done Scanning', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
