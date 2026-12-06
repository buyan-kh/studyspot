import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../models/study_spot.dart';
import '../spot_style.dart';
import '../theme.dart';
import '../widgets/amenity_sheet.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import '../widgets/spot_card.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  SpotCategory? _category;
  Set<String> _amenities = {};
  String? _selectedId = 'mlk';
  int _cameraReset = 0;

  bool _searching = false;

  void _showMap() {
    setState(() => _searching = false);
    _searchFocus.unfocus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = StoreScope.of(context);
    if (store.tab != 1) _searching = false;
    final pending = store.takePendingSelection();
    if (pending != null) {
      _selectedId = pending;
      _searching = false;
      _category = null;
      _amenities = {};
      _search.clear();
      _cameraReset++;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _openAmenities() async {
    _showMap();
    final next = await showAmenitySheet(context, _amenities);
    if (mounted && next != null) setState(() => _amenities = next);
  }

  void _clearFilters() {
    setState(() {
      _search.clear();
      _category = null;
      _amenities = {};
    });
  }

  void _selectResult(StudySpot spot) {
    _searchFocus.unfocus();
    setState(() {
      _selectedId = spot.id;
      _searching = false;
      _cameraReset++;
    });
  }

  Future<void> _openResults(List<StudySpot> spots) async {
    final spot = await showModalBottomSheet<StudySpot>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder:
          (context) => FractionallySizedBox(
            heightFactor: 0.72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    'Study spots on the map',
                    style: nunito(size: 22, weight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: _MapResults(
                    spots: spots,
                    onSelect: (spot) => Navigator.pop(context, spot),
                    onClear: () {
                      Navigator.pop(context);
                      _clearFilters();
                    },
                  ),
                ),
              ],
            ),
          ),
    );
    if (mounted && spot != null) _selectResult(spot);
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
    final selected = spots.where((spot) => spot.id == _selectedId).firstOrNull;
    final searching = _searching;
    final count = spots.length;
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 475;
          final showChrome = constraints.maxHeight >= 180;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showChrome && (!searching || !compact))
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, compact ? 4 : 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Campus map',
                              style: nunito(
                                size: compact ? 22 : 30,
                                weight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            if (!compact)
                              Text(
                                'SJSU & downtown San José',
                                style: nunito(size: 13, color: AppColors.muted),
                              ),
                          ],
                        ),
                      ),
                      if (!searching)
                        TextButton.icon(
                          onPressed: () => _openResults(spots),
                          icon: const Icon(Icons.list_rounded, size: 18),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.navy,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          label: Text(count == 1 ? '1 spot' : '$count spots'),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        focusNode: _searchFocus,
                        onTap: () => setState(() => _searching = true),
                        onChanged: (_) => setState(() => _searching = true),
                        onSubmitted: (_) => _showMap(),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search study spots',
                          prefixIcon:
                              searching
                                  ? IconButton(
                                    tooltip: 'Show map',
                                    onPressed: _showMap,
                                    icon: const Icon(Icons.arrow_back_rounded),
                                  )
                                  : const Icon(Icons.search_rounded),
                          suffixIcon:
                              _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () => setState(_search.clear),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip:
                          _amenities.isEmpty
                              ? 'Filters'
                              : 'Filters (${_amenities.length} active)',
                      style: IconButton.styleFrom(
                        foregroundColor:
                            _amenities.isEmpty
                                ? AppColors.navy
                                : AppColors.coralDeep,
                        backgroundColor:
                            _amenities.isEmpty ? Colors.white : AppColors.blush,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _openAmenities,
                      icon: Badge.count(
                        count: _amenities.length,
                        isLabelVisible: _amenities.isNotEmpty,
                        child: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              if (searching)
                Expanded(
                  child: TextFieldTapRegion(
                    child: _MapResults(
                      spots: spots,
                      onSelect: _selectResult,
                      onClear: _clearFilters,
                    ),
                  ),
                )
              else ...[
                if (constraints.maxHeight > 325) ...[
                  CategoryChips(
                    selected: _category,
                    onSelect:
                        (category) => setState(() {
                          _category = category == _category ? null : category;
                        }),
                  ),
                  const SizedBox(height: 6),
                ],
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CampusMap(
                          spots: spots,
                          selectedId: selected?.id,
                          showReference: store.profile.showLocation,
                          resetToken: _cameraReset,
                          onSelect:
                              (spot) => setState(() => _selectedId = spot.id),
                          onBackgroundTap:
                              () => setState(() => _selectedId = null),
                          onToggleReference:
                              () => store.setShowLocation(
                                !store.profile.showLocation,
                              ),
                        ),
                        if (spots.isEmpty)
                          Center(
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  2,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('No spots match that search.'),
                                    TextButton(
                                      onPressed: _clearFilters,
                                      child: const Text('Clear filters'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (constraints.maxHeight >= 300)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: _MapLegend(),
                  ),
                if (selected != null && constraints.maxHeight >= 280)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: SpotPreviewCard(spot: selected),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MapResults extends StatelessWidget {
  const _MapResults({
    required this.spots,
    required this.onSelect,
    required this.onClear,
  });

  final List<StudySpot> spots;
  final ValueChanged<StudySpot> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ListView.separated(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: spots.isEmpty ? 1 : spots.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (spots.isEmpty) {
            return EmptyHint(
              icon: Icons.search_off_rounded,
              message: 'No spots match that search.',
              actionLabel: 'Clear filters',
              onAction: onClear,
            );
          }
          final spot = spots[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 4,
            ),
            leading: Icon(categoryIcon(spot.category), color: AppColors.navy),
            title: Text(spot.name, style: nunito(weight: FontWeight.w800)),
            subtitle: Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(spot: spot),
            ),
            trailing: const Icon(Icons.place_outlined),
            onTap: () => onSelect(spot),
          );
        },
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  const _MapLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 4,
      children: [
        for (final status in SeatStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 9, color: statusColor(status)),
              const SizedBox(width: 5),
              Text(
                seatStatusLabel(status),
                style: nunito(size: 11, weight: FontWeight.w800),
              ),
            ],
          ),
      ],
    );
  }
}
