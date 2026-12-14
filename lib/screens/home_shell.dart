import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/image_item.dart';
import '../providers/auth_provider.dart';
import '../providers/gallery_provider.dart';
import 'gallery_screen.dart';
import 'upload_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  StreamSubscription<ImageItem>? _sub;

  @override
  void initState() {
    super.initState();
    final myUid = context.read<AuthProvider>().uid;
    // Live alert: someone ELSE added an image
    _sub = context
        .read<GalleryProvider>()
        .newUploads
        .where((item) => item.uploaderId != myUid)
        .listen(_showAlert);
  }

  void _showAlert(ImageItem item) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('${item.uploaderName} uploaded "${item.name}"'),
        action: SnackBarAction(
            label: 'VIEW', onPressed: () => setState(() => _index = 1)),
      ));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: const [UploadScreen(), GalleryScreen()],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: kGreen,
        unselectedItemColor: Colors.black87,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Upload'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_outlined), label: 'Images'),
        ],
      ),
    );
  }
}
