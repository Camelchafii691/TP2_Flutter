import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.product,
    required this.placeholder,
  });

  final Map<String, dynamic>? product;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final image = product?['image'];
    if (image is Blob) {
      return Image.memory(
        image.bytes,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    final url = product?['imageUrl'];
    if (url is String && url.trim().isNotEmpty) {
      return Image.network(
        url.trim(),
        fit: BoxFit.contain,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    return placeholder;
  }
}
