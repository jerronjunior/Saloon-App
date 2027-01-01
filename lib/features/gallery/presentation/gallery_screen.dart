import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  static const _cats = [
    'All',
    'Hairstyles',
    'Hair Colours',
    'Makeup',
    'Transformations',
    'Bridal Looks',
  ];

  String _selectedCat = 'All';

  @override
  Widget build(BuildContext context) {
    final favIds = ref.watch(favouritesProvider).galleryIds;

    return Scaffold(
      appBar: AppBar(title: const Text('Gallery & Inspiration')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = _cats[i];
                final active = _selectedCat == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: active,
                  selectedColor: AppColors.darkCharcoal,
                  labelStyle: TextStyle(color: active ? Colors.white : null, fontSize: 12.5),
                  onSelected: (_) => setState(() => _selectedCat = c),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<GalleryPhoto>>(
              future: ref.read(galleryRepositoryProvider).getGalleryPhotos(category: _selectedCat),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.champagneGold),
                  );
                }
                final photos = snap.data!;
                // True 2-column Masonry layout splitting even/odd items naturally
                final leftCol = <GalleryPhoto>[];
                final rightCol = <GalleryPhoto>[];
                for (int i = 0; i < photos.length; i++) {
                  (i.isEven ? leftCol : rightCol).add(photos[i]);
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: leftCol
                              .map((p) => _GalleryTile(
                                    photo: p,
                                    isFav: favIds.contains(p.id),
                                    onFav: () =>
                                        ref.read(favouritesProvider.notifier).toggleGallery(p.id),
                                    onOpen: () => _openFullScreen(context, p),
                                  ))
                              .toList(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: rightCol
                              .map((p) => _GalleryTile(
                                    photo: p,
                                    isFav: favIds.contains(p.id),
                                    onFav: () =>
                                        ref.read(favouritesProvider.notifier).toggleGallery(p.id),
                                    onOpen: () => _openFullScreen(context, p),
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openFullScreen(BuildContext context, GalleryPhoto photo) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              child: Center(
                child: SalonNetworkImage(url: photo.imageUrl, fit: BoxFit.contain),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ),
                        const Spacer(),
                        CircleAvatar(
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            icon: const Icon(Icons.share_outlined, color: Colors.white),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: photo.imageUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Link copied to share "${photo.title}"')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    GlassPanel(
                      tint: AppColors.darkCharcoal.withValues(alpha: 0.78),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            photo.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: Colors.white),
                          ),
                          Text(
                            '${photo.category} · Styled by ${photo.stylistName}',
                            style: const TextStyle(color: AppColors.softBeige, fontSize: 12.5),
                          ),
                          const SizedBox(height: 14),
                          LuxuryGoldButton(
                            label: 'Book a Similar Service',
                            icon: Icons.calendar_month_rounded,
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.go('/booking?serviceId=${photo.relatedServiceId}');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  final GalleryPhoto photo;
  final bool isFav;
  final VoidCallback onFav;
  final VoidCallback onOpen;

  const _GalleryTile({
    required this.photo,
    required this.isFav,
    required this.onFav,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Perspective3DCard(
        padding: EdgeInsets.zero,
        borderRadius: 20,
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: photo.aspectRatio,
                  child: SalonNetworkImage(
                    url: photo.imageUrl,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: GestureDetector(
                    onTap: onFav,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white.withValues(alpha: 0.88),
                      child: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 16,
                        color: isFav ? AppColors.roseRed : AppColors.darkCharcoal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    photo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  Text(
                    photo.stylistName,
                    style: const TextStyle(fontSize: 11, color: AppColors.mutedBrown),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
