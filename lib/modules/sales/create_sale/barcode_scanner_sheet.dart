import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerSheet extends StatefulWidget {
  final void Function(String code) onCode;
  const BarcodeScannerSheet({super.key, required this.onCode});

  @override
  State<BarcodeScannerSheet> createState() => _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends State<BarcodeScannerSheet> {
  bool _handled = false;
  final MobileScannerController _controller = MobileScannerController(formats: [BarcodeFormat.code39, BarcodeFormat.code128, BarcodeFormat.ean13]);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 50,
            height: 5,
            decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(height: 12),
          const Text('Escanea código (Code 39, 128, EAN13)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  if (_handled) return;
                  final barcodes = capture.barcodes;
                  if (barcodes.isEmpty) return;
                  final code = barcodes.first.rawValue;
                  if (code == null) return;
                  _handled = true;
                  widget.onCode(code.trim());
                  Navigator.of(context).maybePop();
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () async {
              await _controller.toggleTorch();
              setState(() {});
            },
            icon: const Icon(Icons.flashlight_on_outlined),
            label: const Text('Flash'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
