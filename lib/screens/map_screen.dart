import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../models/study_spot.dart';
import '../open_spot.dart';
import '../spot_style.dart';
import '../theme.dart';
import '../widgets/amenity_sheet.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import '../widgets/nest_header.dart';
import '../widgets/spot_card.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _search = TextEditingController();
  SpotCategory? _category;
  Set<String> _amenities = {};
  String? _selectedId = 'mlk';
  String? _appliedPending;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pending = StoreScope.of(context).takePendingSelection();
    if (pending != null && pending != _appliedPending) {
      _appliedPending = pending;
      _selectedId = pending;
      _category = null;
      _amenities = {};
      _search.clear();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openAmenities() async {
    final next = await showAmenitySheet(context, _amenities);
    if (next != null) setState(() => _amenities = next);
  }

  void _toggleAmenity(String tag) {
    setState(() {
      final next = {..._amenities};
      if (!next.add(tag)) next.remove(tag);
      _amenities = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final spots = filterSpots(
      store.spots,
      category: _category,
      amenities: _amenities,
      query: _search.text,
    );
    StudySpot? selected;
    for (final spot in spots) {
      if (spot.id == _selectedId) {
        selected = spot;
        break;
      }
    }

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Padding(
      padding: EdgeInsets.only(bottom: nestNavClearance(context)),
      child: Column(
        children: [
          const NestHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              style: nunito(size: 15, weight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: 'Search this area',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'Filters',
                  onPressed: _openAmenities,
                  icon: Icon(
                    Icons.tune_rounded,
                    color:
                        _amenities.isEmpty ? AppColors.muted : AppColors.coral,
                  ),
                ),
              ),
            ),
          ),
          if (!keyboardOpen) ...[
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  SelectChip(
                    label: 'All',
                    selected: _category == null,
                    onTap: () => setState(() => _category = null),
                  ),
                  const SizedBox(width: 8),
                  for (final item in const [
                    (SpotCategory.library, 'Libraries'),
                    (SpotCategory.cafe, 'Cafes'),
                    (SpotCategory.lounge, 'Lounges'),
                    (SpotCategory.studyRoom, 'Study Rooms'),
                    (SpotCategory.outdoor, 'Outdoors'),
                  ]) ...[
                    SelectChip(
                      label: item.$2,
                      selected: _category == item.$1,
                      onTap:
                          () => setState(() {
                            _category = _category == item.$1 ? null : item.$1;
                          }),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final tag in quickAmenities) ...[
                    SelectChip(
                      label: tag,
                      icon: amenityIcon(tag),
                      selected: _amenities.contains(tag),
                      onTap: () => _toggleAmenity(tag),
                    ),
                    const SizedBox(width: 8),
                  ],
                  SelectChip(
                    label: 'More',
                    selected: _amenities.any(
                      (tag) => !quickAmenities.contains(tag),
                    ),
                    onTap: _openAmenities,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final current = selected;
                  final overlay =
                      current != null && constraints.maxHeight >= 280
                          ? SpotPreviewCard(spot: current)
                          : _MapCaption(spot: current, empty: spots.isEmpty);
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CampusMap(
                          spots: spots,
                          selectedId: current?.id,
                          showLegend: true,
                          showUser: store.profile.showLocation,
                          onSelect:
                              (spot) => setState(() => _selectedId = spot.id),
                          onBackgroundTap:
                              () => setState(() => _selectedId = null),
                          onUseLocation: () => store.setShowLocation(true),
                        ),
                      ),
                      Positioned(left: 8, right: 8, bottom: 8, child: overlay),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapCaption extends StatelessWidget {
  const _MapCaption({required this.spot, required this.empty});

  final StudySpot? spot;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final message =
        empty
            ? 'No spots match that search.'
            : spot == null
            ? 'Tap a pin to see a study spot.'
            : spot!.name;
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      elevation: 2,
      shadowColor: const Color(0x22000000),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: spot == null ? null : () => openSpotDetail(context, spot!.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: nunito(
                    weight: FontWeight.w800,
                    color: spot == null ? AppColors.muted : AppColors.navy,
                  ),
                ),
              ),
              if (spot != null)
                const Icon(Icons.chevron_right_rounded, color: AppColors.coral),
            ],
          ),
        ),
      ),
    );
  }
}
