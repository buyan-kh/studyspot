import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../models/study_spot.dart';
import '../theme.dart';
import '../widgets/amenity_sheet.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import '../widgets/nest_header.dart';
import '../widgets/spot_card.dart';
import 'profile_pages.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  SpotCategory? _category;
  Set<String> _amenities = {};

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openAmenities() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final next = await showAmenitySheet(context, _amenities);
    if (mounted && next != null) setState(() => _amenities = next);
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

    return Column(
      children: [
        NestHeader(
          trailing: IconButton(
            tooltip: 'Notifications',
            onPressed: () => openNotifications(context),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.navy,
            ),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    style: nunito(size: 15, weight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'Search spots near SJSU',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_search.text.isNotEmpty)
                            IconButton(
                              tooltip: 'Clear search',
                              onPressed: _search.clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                          IconButton(
                            tooltip:
                                _amenities.isEmpty
                                    ? 'Filters'
                                    : 'Filters (${_amenities.length} active)',
                            onPressed: _openAmenities,
                            icon: Badge.count(
                              isLabelVisible: _amenities.isNotEmpty,
                              count: _amenities.length,
                              child: Icon(
                                Icons.tune_rounded,
                                color:
                                    _amenities.isEmpty
                                        ? AppColors.muted
                                        : AppColors.coralDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CategoryChips(
                  selected: _category,
                  onSelect:
                      (category) => setState(() {
                        _category = category == _category ? null : category;
                      }),
                ),
              ),
              if (spots.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: SizedBox(
                      height: 166,
                      child: CampusMap(
                        spots: spots,
                        showReference: store.profile.showLocation,
                        onOpen: () => store.openTab(1),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
                  child: Text(
                    'Nearby Study Spots',
                    style: nunito(size: 22, weight: FontWeight.w800),
                  ),
                ),
              ),
              if (spots.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyHint(
                    icon: Icons.search_off_rounded,
                    message: 'No spots match that search.',
                    actionLabel: 'Clear filters',
                    onAction:
                        () => setState(() {
                          _search.clear();
                          _category = null;
                          _amenities = {};
                        }),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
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
