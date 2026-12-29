import 'package:flutter/material.dart';

class BookImage extends StatelessWidget {
  final dynamic url;
  final double size;
  const BookImage(this.url, {super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF00A8B5);
    final placeholder = ColoredBox(
      color: teal.withValues(alpha: 0.12),
      child: Center(child: Icon(Icons.menu_book_rounded, size: size * .5, color: teal)),
    );
    // نفك الصورة بحجم قريب من حجم عرضها لتوفير الذاكرة
    final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context) * 1.5).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: size,
        height: size * 1.25,
        child: url == null
            ? placeholder
            : Image.network(
                '$url',
                fit: BoxFit.cover,
                cacheWidth: decodeWidth,
                gaplessPlayback: true,
                frameBuilder: (_, child, frame, sync) => sync || frame != null ? child : placeholder,
                errorBuilder: (_, __, ___) => placeholder,
              ),
      ),
    );
  }
}
