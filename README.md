# StudyNest

StudyNest is a campus study spot finder for CMPE 137. It helps SJSU students see which libraries, cafes, lounges, study rooms, and outdoor tables are nearby, what they offer, and how full they feel.

The spots and the demo student (Buyan, CS @ SJSU) live in memory. Closing the app brings the original sample data back. Nothing is saved on the phone.

## Features

- Welcome screen, then a signed-in home of nearby spots
- Search, category chips, and amenity filters
- A campus map with pins for open, almost full, full, and unknown
- Spot details with notes, noise, safety, and a directions button that opens Apple Maps
- Save and unsave favorites
- Add a spot with a map pin, amenities, and a photo from the camera or photo library
- Profile, notifications, settings, feedback, and sign out

## Run it on an iPhone

You need a Mac with Xcode and the current Flutter stable (3.50 or newer). The iOS project uses that version's scene setup and Swift packages. If Xcode says `FlutterSceneDelegate` or the Flutter package is missing, run `flutter upgrade`, then `flutter pub get`, and try again.

1. In this folder, run `flutter pub get`.
2. Open the iOS project in Xcode with `open ios/Runner.xcworkspace`.
3. Select the Runner target, open Signing & Capabilities, and choose your Team. A free Apple ID works. The bundle id is `com.buyankh.studynest`. If Xcode says that id is already taken, change it to something unique like `com.yourname.studynest`.
4. Plug in the iPhone, unlock it, and tap Trust. On iOS 16 and newer, turn on Developer Mode under Settings, Privacy & Security.
5. From this folder, run `flutter run` and pick the iPhone. You can also press Run in Xcode.

The first install from a free Apple ID asks you to trust the developer on the phone: Settings, General, VPN & Device Management, then trust your Apple ID.

The first time you add a photo, iOS asks for the camera or photo library. Tap Allow. Get Directions opens Apple Maps. The location button only drops a dot on the campus map. It does not use GPS.

## Demo script

Record in portrait. Turn on Do Not Disturb so a banner does not cover the screen.

1. Launch the app. The welcome screen is the logo. Tap Continue.
2. On Home, scroll the nearby spots, tap Cafes, then clear it. Try the search box.
3. Open a spot, such as the King Library. Tap the heart to unsave it, then tap it again to save it. Tap Get Directions and show Maps opening, then come back.
4. Open Map. Tap a pin, then View Details. Tap Use my location if you want the blue dot.
5. Tap the + button. Name a spot, drop a pin, pick a category, add a photo, choose an amenity, and tap Add Spot. The new pin shows on the map.
6. Open Favorites and show the saved list.
7. Open Profile. The goal moves forward after you add a spot. Edit the name, then open Notifications.
8. Sign out. The screen says "See you next study session." Tap Continue to come back in.

Restart the app before a second take if you want the original Buyan profile and the original spots.
