import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../models/study_spot.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nest_header.dart';
import '../widgets/spot_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  SpotCategory? _category;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final saved = store.savedCount;
    final spots = filterSpots(
      store.spots,
      category: _category,
      favoritesOnly: true,
    );

    return Column(
      children: [
        const NestHeader(),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Favorites',
                        style: nunito(size: 28, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        saved == 1
                            ? '1 saved study spot'
                            : '$saved saved study spots',
                        style: nunito(
                          size: 14,
                          weight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CategoryChips(
                  allLabel: 'All $saved',
                  selected: _category,
                  onSelect:
                      (category) => setState(() {
                        _category = category == _category ? null : category;
                      }),
                ),
              ),
              if (spots.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyHint(
                    icon: Icons.favorite_border_rounded,
                    message:
                        saved == 0
                            ? 'Save a spot with the heart and it will live here.'
                            : 'No saved spots in this filter.',
                    actionLabel:
                        saved == 0 ? 'Browse spots' : 'Show all favorites',
                    onAction:
                        saved == 0
                            ? () => store.openTab(0)
                            : () => setState(() => _category = null),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
                  sliver: SliverList.separated(
                    itemCount: spots.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder:
                        (context, index) => SpotCard(spot: spots[index]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
