import 'package:flutter/material.dart';

/// Datos para mostrar un ítem de "Recientemente leídos".
class RecentListItemData {
  final String title;
  final String subtitle;
  final String imageUrl;

  const RecentListItemData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

/// Widget que representa un ítem en la lista "Recientemente leídos".
class RecentListItem extends StatelessWidget {
  final RecentListItemData data;
  final VoidCallback onTap;

  const RecentListItem({
    super.key,
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: _buildThumbnail(),
        title: Text(data.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(data.subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (data.imageUrl.isEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.picture_as_pdf, size: 24, color: Colors.black54),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        data.imageUrl,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 48,
            height: 48,
            color: Colors.grey.shade300,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image, size: 24, color: Colors.black54),
          );
        },
      ),
    );
  }
}
