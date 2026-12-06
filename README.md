# StudyNest

StudyNest is an SJSU study spot finder built in Flutter for the CMPE 137 demo. Browse sample study spots, check seat availability, save favorites, and place a new spot on the campus map.

## Run the local demo in Chrome

Install Flutter stable 3.50 or newer and Google Chrome. From this folder, run:

```sh
flutter pub get
flutter run -d chrome
```

The app opens in Chrome in a portrait layout. For a repeatable recording at phone size, open Chrome DevTools, toggle the device toolbar, and choose an iPhone 14 or set the viewport to **390 × 844**. Reload the page before each take to restore the sample spots and the demo profile.

To compile and serve a local web build:

```sh
flutter build web --no-web-resources-cdn
python3 -m http.server 8000 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:8000` in Chrome. To check the source and run the tests:

```sh
flutter analyze
flutter test
```

## Run on an iPhone

Install Xcode and Flutter stable 3.50 or newer on a Mac. Run `flutter pub get`, open `ios/Runner.xcworkspace` in Xcode, and choose your Team in the Runner target's Signing & Capabilities settings. If the bundle ID `com.buyankh.studynest` is already taken, choose a unique one. Connect and trust the phone, enable Developer Mode when prompted, then run `flutter run` and select the device.

## Recording walkthrough

1. **Home** — Tap **Continue** once. Try **Cafes**, search for **Voyager**, and open the amenity filters. Clear the filters and open King Library.
2. **Spot details and favorites** — Show the seat count, amenities, noise and safety notes. Tap the heart to toggle the saved state, then check **Favorites**. **Get Directions** opens Apple Maps. Return to StudyNest after showing it.
3. **Map** — Zoom in, pan, and reset the view. Tap a colored pin and open its detail card. Use the spot count to open the results list, then try searching directly from the map.
4. **Add Spot** — Name the spot **Clark Hall Nook**. Tap **Pin on Map**, place a pin, and confirm **Use this pin**. Choose a category, attach a photo through **Photo library**, and pick an amenity and a safety rating. Add a short note and submit. The map opens with the new pin selected. Save it and show it in **Favorites**.
5. **Profile** — Show the updated weekly goal. Edit the display name, then briefly show notification preferences, settings, and feedback. Finish on the map or Favorites.

Keep one campus photo handy for step 4. Occupancy, distances, and the profile are sample data held in memory. The map is an offline campus diagram with a few simplified downtown San José landmarks and an optional fixed reference point. A typed location without a pin uses the campus center on the diagram. **Get Directions** opens a place-name search. Notification preferences and feedback are local demo interactions.

## Code layout

- `lib/screens/` contains the tab screens and detail routes.
- `lib/widgets/campus_map.dart` handles the map camera, markers, and taps. `lib/widgets/campus_map_art.dart` draws the diagram in the same coordinate space as the pins.
- `lib/data/spot_store.dart` manages shared demo state, filtering, favorites, and newly added spots.
- `test/` covers the demo navigation, map interactions, and in-memory state.
