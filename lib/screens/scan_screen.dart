import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../utils/constants.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _loading = false;
  bool _isScanning = true;
  final MobileScannerController controller = MobileScannerController();

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning || _loading) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final Barcode barcode = barcodes.first;
    final String code = (barcode.rawValue ?? '').trim();
    if (code.isEmpty) return;

    setState(() {
      _isScanning = false;
      _loading = true;
    });

    try {
      int pointsToAdd = 10;
      Map<String, dynamic>? addResp;
      try {
        addResp = await ApiService().addRewardForQr(points: pointsToAdd);
      } catch (e) {
        debugPrint('addRewardForQr error: $e');
      }

      if (mounted) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Row(children: [Icon(Icons.recycling_rounded, color: kPrimaryGreen), SizedBox(width: 8), Text('Item scanned')]),
            content: const Text('Your item was recognized. Please place it into a smart bin to complete the activity.'),
            actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK', style: TextStyle(color: kPrimaryGreen)))],
          ),
        );
      }

      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (addResp != null && addResp['success'] == true) {
        final int earned = addResp['pointsAdded'] is int ? addResp['pointsAdded'] : (addResp['pointsAdded'] is num ? (addResp['pointsAdded'] as num).toInt() : pointsToAdd);

        try {
          await auth.fetchProfile();
        } catch (_) {}

        if (mounted) {
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Row(children: [Icon(Icons.check_circle, color: kPrimaryGreen), SizedBox(width: 8), Text('Recycling successful!')]),
              content: Text('You earned $earned EcoPoints and your transaction is now visible in your history.'),
              actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK', style: TextStyle(color: kPrimaryGreen)))],
            ),
          );
        }
      } else {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('No confirmation'),
              content: const Text('Unable to add points at this time. Please try again later.'),
              actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK', style: TextStyle(color: kPrimaryGreen)))],
            ),
          );
        }
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        _showResult(false, 'Scan failed', 'Unable to read barcode. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String? _parseItemType(String raw) {
    final allowed = {'plastic', 'glass', 'metal', 'paper'};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is String) {
        final candidate = decoded.trim().toLowerCase();
        if (allowed.contains(candidate)) return candidate;
      } else if (decoded is Map<String, dynamic>) {
        final keys = ['type', 'itemType', 'materialType', 'material'];
        for (final k in keys) {
          if (decoded.containsKey(k)) {
            final val = (decoded[k] ?? '').toString().trim().toLowerCase();
            if (allowed.contains(val)) return val;
          }
        }
      }
    } catch (_) {}

    final candidate = raw.trim().toLowerCase();
    if (allowed.contains(candidate)) return candidate;

    return null;
  }

  void _showResult(bool success, String title, String message) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(children: [Icon(success ? Icons.check_circle : Icons.error, color: success ? kPrimaryGreen : Colors.red), const SizedBox(width: 8), Text(title)]),
        content: Text(message),
        actions: [TextButton(onPressed: () { Navigator.of(ctx).pop(); if (success) { Navigator.of(context).pop(); } else { setState(() => _isScanning = true); } }, child: const Text('OK', style: TextStyle(color: kPrimaryGreen)))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(borderColor: kPrimaryGreen, borderRadius: 12, borderLength: 30, borderWidth: 8, cutOutSize: 280),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        const Icon(Icons.qr_code_scanner_rounded, color: kPrimaryGreen),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Scan recyclable item', style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text('Use QR or a supported item code to begin your recycling flow.', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(24)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Quick steps', style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text('1. Scan the item • 2. Drop it in a smart bin • 3. Earn EcoPoints', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(onPressed: () => controller.toggleTorch(), icon: const Icon(Icons.flash_on_rounded, color: kPrimaryGreen)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading)
            Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator(color: kPrimaryGreen))),
        ],
      ),
    );
  }
}

class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  const QrScannerOverlayShape({this.borderColor = Colors.red, this.borderRadius = 0, this.borderLength = 40, this.borderWidth = 10, this.cutOutSize = 250});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero)
      ..addRect(Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final backgroundPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect)
      ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize), Radius.circular(borderRadius)));

    canvas.drawPath(backgroundPath, Paint()..color = Colors.black54..style = PaintingStyle.fill);

    final cutOutRect = Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize);
    final path = Path();
    path.moveTo(cutOutRect.left, cutOutRect.top + borderLength);
    path.lineTo(cutOutRect.left, cutOutRect.top + borderRadius);
    path.arcToPoint(Offset(cutOutRect.left + borderRadius, cutOutRect.top), radius: Radius.circular(borderRadius));
    path.lineTo(cutOutRect.left + borderLength, cutOutRect.top);

    path.moveTo(cutOutRect.right - borderLength, cutOutRect.top);
    path.lineTo(cutOutRect.right - borderRadius, cutOutRect.top);
    path.arcToPoint(Offset(cutOutRect.right, cutOutRect.top + borderRadius), radius: Radius.circular(borderRadius));
    path.lineTo(cutOutRect.right, cutOutRect.top + borderLength);

    path.moveTo(cutOutRect.right, cutOutRect.bottom - borderLength);
    path.lineTo(cutOutRect.right, cutOutRect.bottom - borderRadius);
    path.arcToPoint(Offset(cutOutRect.right - borderRadius, cutOutRect.bottom), radius: Radius.circular(borderRadius));
    path.lineTo(cutOutRect.right - borderLength, cutOutRect.bottom);

    path.moveTo(cutOutRect.left + borderLength, cutOutRect.bottom);
    path.lineTo(cutOutRect.left + borderRadius, cutOutRect.bottom);
    path.arcToPoint(Offset(cutOutRect.left, cutOutRect.bottom - borderRadius), radius: Radius.circular(borderRadius));
    path.lineTo(cutOutRect.left, cutOutRect.bottom - borderLength);

    canvas.drawPath(path, Paint()..color = borderColor..style = PaintingStyle.stroke..strokeWidth = borderWidth);
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderRadius: borderRadius,
      borderLength: borderLength,
      borderWidth: borderWidth,
      cutOutSize: cutOutSize * t,
    );
  }
}
