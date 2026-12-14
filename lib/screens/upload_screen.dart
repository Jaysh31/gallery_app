import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/gallery_provider.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = context.read<GalleryProvider>();
    final auth = context.read<AuthProvider>();
    final error =
        await provider.submit(_nameCtrl.text, auth.uid!, auth.username!);
    if (!mounted) return;
    if (error == null) _nameCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Uploaded successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<GalleryProvider>();
    return p.pickedImage == null ? _pickerView(p) : _previewView(p);
  }

  // Screen 1: choose source
  Widget _pickerView(GalleryProvider p) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _DashedBox(
            height: 220,
            onTap: () => p.pick(ImageSource.gallery),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image, size: 72, color: kGreen),
                SizedBox(height: 8),
                Text('Browser Gallery',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Row(children: [
              Expanded(child: Divider()),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8), child: Text('OR')),
              Expanded(child: Divider()),
            ]),
          ),
          _DashedBox(
            height: 70,
            onTap: () => p.pick(ImageSource.camera),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_camera, color: kGreen),
                SizedBox(width: 12),
                Text('Open camera', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Screen 2: preview + reference name + submit
  Widget _previewView(GalleryProvider p) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            children: [
              Image.file(p.pickedImage!,
                  width: double.infinity, height: 420, fit: BoxFit.cover),
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: p.isUploading ? null : p.clearPicked,
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.close, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                hintText: 'Reference Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          p.isUploading
              ? const CircularProgressIndicator(color: kGreen)
              : ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGreen,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Submit',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
        ],
      ),
    );
  }
}

/// Green dashed rounded box (no extra package needed)
class _DashedBox extends StatelessWidget {
  final double height;
  final Widget child;
  final VoidCallback onTap;
  const _DashedBox(
      {required this.height, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: _DashPainter(),
          child: SizedBox(height: height, width: double.infinity, child: child),
        ),
      );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(16)));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 10), paint);
        d += 16;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
