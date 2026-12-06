import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'boutique_theme.dart';
import 'product_details_page.dart';
import 'product_photo.dart';

const _background = BoutiqueTheme.background;
const _surface = Color(0xFFFFFFFF);
const _ink = BoutiqueTheme.ink;
const _muted = BoutiqueTheme.muted;
const _accent = BoutiqueTheme.forest;
const _border = BoutiqueTheme.line;

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late final _vetements = FirebaseFirestore.instance
      .collection('vetements')
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: BoutiqueTheme.sage,
              child: Icon(Icons.checkroom_outlined, color: _accent, size: 22),
            ),
            SizedBox(width: 10),
            Text('Dressing Bis', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _border),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _vetements,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Erreur Firestore : ${snapshot.error}');
                  return const Center(
                    child: Text('Impossible de charger les vêtements.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: _accent),
                  );
                }

                final documents = snapshot.data!.docs;
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = switch (constraints.maxWidth) {
                      < 540 => 1,
                      < 860 => 2,
                      _ => 3,
                    };
                    final horizontalPadding = columns == 1 ? 16.0 : 28.0;

                    return CustomScrollView(
                      slivers: [
                        if (documents.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: const BoutiqueEmptyState(
                              icon: Icons.checkroom_outlined,
                              title: 'La sélection arrive bientôt',
                              message:
                                  'Les vêtements disponibles apparaîtront ici.',
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              28,
                              horizontalPadding,
                              28,
                            ),
                            sliver: SliverGrid.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 24,
                                    mainAxisSpacing: 24,
                                    mainAxisExtent: 390,
                                  ),
                              itemCount: documents.length,
                              itemBuilder: (context, index) {
                                final vetement = documents[index].data();
                                return InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) =>
                                            ProductDetailsPage(
                                              vetementId: documents[index].id,
                                              vetement: vetement,
                                            ),
                                      ),
                                    );
                                  },
                                  child: _ProductCard(vetement: vetement),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.vetement});

  final Map<String, dynamic> vetement;

  @override
  Widget build(BuildContext context) {
    final title = (vetement['titre'] as String? ?? '').trim();
    final size = (vetement['taille'] as String? ?? '').trim();
    final price = vetement['prix'] as num?;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: _surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFFF0F2ED),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: ProductPhoto(
                      product: vetement,
                      placeholder: const _PhotoPlaceholder(),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      size.isEmpty ? 'Taille —' : 'Taille $size',
                      style: const TextStyle(
                        color: _accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? 'Vêtement' : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        price == null ? '—' : '${price.toStringAsFixed(2)} DH',
                        style: textTheme.titleLarge?.copyWith(
                          color: _accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 17,
                      backgroundColor: BoutiqueTheme.sage,
                      child: Icon(
                        Icons.arrow_forward,
                        color: _accent,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: _background,
      child: Center(
        child: Icon(Icons.checkroom_outlined, size: 44, color: _muted),
      ),
    );
  }
}
