import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../models/study_spot.dart';
import '../open_spot.dart';
import '../theme.dart';
import 'common.dart';
import 'spot_image.dart';

class SpotCard extends StatelessWidget {
  const SpotCard({super.key, required this.spot});

  final StudySpot spot;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: cardDecoration(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => openSpotDetail(context, spot.id),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 0, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 82,
                          height: 96,
                          child: SpotImage(spot: spot),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              spot.name,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: nunito(
                                size: 15,
                                weight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${spot.area} · ${formatMiles(spot.distanceMiles)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: nunito(
                                size: 12,
                                weight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                StatusBadge(spot: spot),
                                if (spot.isPrivate)
                                  const TagPill(tag: 'Only you'),
                              ],
                            ),
                            if (spot.tags.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              TagWrap(tags: spot.tags, max: 2),
                            ],
                            if (spot.note.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                spot.note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: nunito(
                                  size: 12,
                                  color: AppColors.muted,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _HeartButton(spot: spot),
          ],
        ),
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.spot});

  final StudySpot spot;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return IconButton(
      visualDensity: VisualDensity.standard,
      tooltip: spot.favorite ? 'Remove from favorites' : 'Save to favorites',
      onPressed: () => store.toggleFavorite(spot.id),
      icon: Icon(
        spot.favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: spot.favorite ? AppColors.coralDeep : AppColors.muted,
        size: 20,
      ),
    );
  }
}

class SpotPreviewCard extends StatelessWidget {
  const SpotPreviewCard({super.key, required this.spot});

  final StudySpot spot;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: 'View Details',
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => openSpotDetail(context, spot.id),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox.square(
                          dimension: 46,
                          child: SpotImage(spot: spot),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              spot.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: nunito(
                                size: 14,
                                weight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(spot: spot),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _HeartButton(spot: spot),
          ),
        ],
      ),
    );
  }
}
