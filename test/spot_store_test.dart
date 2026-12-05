import 'package:flutter_test/flutter_test.dart';
import 'package:study_spot/data/spot_store.dart';
import 'package:study_spot/models/study_spot.dart';

void main() {
  test('favorite toggle updates the saved count', () {
    final store = SpotStore();
    expect(store.savedCount, 5);
    expect(store.signedIn, isFalse);

    store.toggleFavorite('mlk');
    final library = store.spots.firstWhere((spot) => spot.id == 'mlk');
    expect(library.favorite, isFalse);
    expect(store.savedCount, 4);

    store.toggleFavorite('mlk');
    expect(store.savedCount, 5);
  });

  test('filters match category, amenities, search, and favorites', () {
    final store = SpotStore();

    final quietLibraries = filterSpots(
      store.spots,
      category: SpotCategory.library,
      amenities: {'Quiet'},
    );
    expect(quietLibraries.map((spot) => spot.id), ['mlk']);

    final savedCafes = filterSpots(
      store.spots,
      category: SpotCategory.cafe,
      favoritesOnly: true,
    );
    expect(savedCafes.single.id, 'voyager');

    expect(filterSpots(store.spots, query: 'voyager').single.id, 'voyager');
    expect(filterSpots(store.spots, query: 'no such room'), isEmpty);
  });

  test('adding a spot opens the map and moves the weekly goal', () {
    final store = SpotStore();
    final before = store.profile.goalDone;
    store.addSpot(
      const StudySpot(
        id: 'new',
        name: 'Clark Hall Nook',
        area: 'Clark Hall',
        distanceMiles: 0.2,
        status: SeatStatus.unknown,
        category: SpotCategory.lounge,
        tags: ['Quiet'],
        note: 'By the window',
        mapX: 0.4,
        mapY: 0.4,
      ),
    );

    expect(store.spots.first.id, 'new');
    expect(store.spotsAdded, 4);
    expect(store.profile.goalDone, before + 1);
    expect(store.tab, 1);
    expect(store.takePendingSelection(), 'new');
    expect(store.takePendingSelection(), isNull);
  });

  test('sign out keeps the demo profile for the next continue', () {
    final store = SpotStore();
    store.signIn();
    store.updateProfile(store.profile.copyWith(name: 'Ava'));
    store.signOut();

    expect(store.signedIn, isFalse);
    expect(store.saidGoodbye, isTrue);
    expect(store.profile.name, 'Ava');

    store.signIn();
    expect(store.signedIn, isTrue);
    expect(store.tab, 0);
    expect(store.profile.name, 'Ava');
  });
}
