import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/image_item.dart';
import '../providers/auth_provider.dart';
import '../providers/gallery_provider.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GalleryProvider>();

    // StreamBuilder = the "live" part. Firestore pushes changes, UI rebuilds.
    return StreamBuilder<List<ImageItem>>(
      stream: provider.images,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final items = snap.data!;
        if (items.isEmpty) return const Center(child: Text('No images yet'));

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 8,
            childAspectRatio: 0.78,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _ImageTile(item: items[i]),
        );
      },
    );
  }
}

class _ImageTile extends StatelessWidget {
  final ImageItem item;
  const _ImageTile({required this.item});

  void _showActions(BuildContext context) {
    final myUid = context.read<AuthProvider>().uid;
    if (item.uploaderId != myUid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Only ${item.uploaderName} can edit this image')),
      );
      return;
    }
    final provider = context.read<GalleryProvider>();
    showModalBottomSheet(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Rename'),
            onTap: () {
              Navigator.pop(sheetCtx);
              _rename(context, provider);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete'),
            onTap: () {
              Navigator.pop(sheetCtx);
              provider.delete(item.id);
            },
          ),
        ]),
      ),
    );
  }

  void _rename(BuildContext context, GalleryProvider provider) {
    final ctrl = TextEditingController(text: item.name);
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dlgCtx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                provider.rename(item.id, ctrl.text.trim());
              }
              Navigator.pop(dlgCtx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showActions(context),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: item.url,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.grey.shade200),
                errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(item.name,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16)),
          Text('by ${item.uploaderName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
