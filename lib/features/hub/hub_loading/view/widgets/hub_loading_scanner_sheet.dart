import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:transportation/features/hub/hub_loading/controller/hub_loading_controller.dart';

class HubLoadingScannerSheet extends StatefulWidget {
  final HubLoadingController controller;

  const HubLoadingScannerSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show({
    required BuildContext context,
    required HubLoadingController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HubLoadingScannerSheet(controller: controller),
    );
  }

  @override
  State<HubLoadingScannerSheet> createState() => _HubLoadingScannerSheetState();
}

class _HubLoadingScannerSheetState extends State<HubLoadingScannerSheet> {
  late final MobileScannerController _scannerController;
  final TextEditingController _manualInputController = TextEditingController();
  final Set<String> _recentlyScanned = {};
  DateTime _lastScanTime = DateTime.now();
  bool _isProcessing = false;
  String _lastStatusMessage = '';
  bool _lastStatusSuccess = true;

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
    if (_isProcessing) return;
    final now = DateTime.now();
    if (now.difference(_lastScanTime).inMilliseconds < 1200) {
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

  Future<void> _handleCodeScanned(String code) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
    });

    final success = await widget.controller.scanByBarcode(code);

    if (mounted) {
      setState(() {
        _isProcessing = false;
        if (success) {
          _recentlyScanned.add(code);
          _lastStatusMessage = 'Scanned: $code';
          _lastStatusSuccess = true;
        } else {
          _lastStatusMessage = 'Failed: $code';
          _lastStatusSuccess = false;
        }
      });
    }
  }

  void _submitManual() {
    final code = _manualInputController.text.trim();
    if (code.isEmpty) return;
    _manualInputController.clear();
    _handleCodeScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.qr_code_scanner, color: Colors.greenAccent, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Scan Consignment / GHU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Point camera at GHU / Consignment barcode',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Torch toggle
                ValueListenableBuilder<MobileScannerState>(
                  valueListenable: _scannerController,
                  builder: (context, state, child) {
                    final isTorchOn = state.torchState == TorchState.on;
                    return IconButton(
                      icon: Icon(
                        isTorchOn ? Icons.flash_on : Icons.flash_off,
                        color: isTorchOn ? Colors.amber : Colors.white70,
                      ),
                      onPressed: () => _scannerController.toggleTorch(),
                    );
                  },
                ),
                // Switch camera
                IconButton(
                  icon: const Icon(Icons.flip_camera_ios, color: Colors.white70),
                  onPressed: () => _scannerController.switchCamera(),
                ),
                // Close
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Scanner View
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: MobileScanner(
                    controller: _scannerController,
                    onDetect: _onDetect,
                  ),
                ),

                // Viewfinder frame
                Container(
                  width: 260,
                  height: 180,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _isProcessing
                          ? Colors.amber
                          : (_lastStatusSuccess && _recentlyScanned.isNotEmpty
                              ? Colors.greenAccent
                              : Colors.white.withValues(alpha: 0.8)),
                      width: 2.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),

                // Status message overlay
                if (_lastStatusMessage.isNotEmpty)
                  Positioned(
                    top: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _lastStatusSuccess
                            ? Colors.green.shade800.withValues(alpha: 0.85)
                            : Colors.red.shade800.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _lastStatusSuccess ? Icons.check_circle : Icons.error_outline,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _lastStatusMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Scanned count badge
                Positioned(
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      'Scanned in session: ${_recentlyScanned.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Manual Input Bar
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: TextField(
                          controller: _manualInputController,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: const InputDecoration(
                            hintText: 'Enter GHU / CN Number manually',
                            hintStyle: TextStyle(color: Colors.white54, fontSize: 13),
                            prefixIcon: Icon(Icons.keyboard, color: Colors.white54, size: 20),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submitManual(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _submitManual,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Scan', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Done Scanning'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
