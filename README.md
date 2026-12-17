# Catlas

Catlas (Campus Cat Care Network) is a Flutter app we are developing for CS310. It aims to help students and staff coordinate the care of stray cats on campus.

Users can look up cats, share sightings, log food and water refills and report cats that need help. Users join their campus organization with a join code.

## Features

- Sign up, log in and log out with email and password
- Join the campus organization with a join code and access its cats, stations and reports
- Browse cat profiles, search by name and filter by campus zone
- Log cat sightings by picking a spot on the campus map, with the time
- View cats' last reported sightings and feeding stations on a campus map
- View feeding stations by time since their last refill and log food or water refills with one tap
- Submit health reports with a location and description, with an option to link them to a cat
- View open reports in a "Needs Help" list and mark them as resolved as the reporter or an admin
- Add, edit and delete cats as an admin

The cat records and photos were imported from our existing campus cat database.

## Optional Features

- Follow cats through a personal "My Tracked Cats" list
- View a cat's sighting history on a map
- Get notifications for new health reports
- Browse adoption and foster listings
- Keep private health records for personal pets
- Belong to more than one organization

## Tech Stack

- Flutter and Dart
- Firebase Authentication for email and password sign-in
- Cloud Firestore for app data and real-time updates
- `provider` for shared app state
- `shared_preferences` for saving the selected zone on the Cats screen
- A static campus map image with sighting and station markers
- Cat photos stored in the repository under `docs/images/cats/` and loaded by URL

## Running the App

**Flutter version:** 3.50.1 (Dart 3.14.0)

1. Clone the repository: `git clone https://github.com/rrafet/catlas.git`
2. Go into the project folder: `cd catlas`
3. Install dependencies: `flutter pub get`
4. Start an Android emulator
5. Run the app: `flutter run`

Create an account in the app with your email and a password of at least 8 characters, then enter the join code `SUCATS`. Admin roles are given only in the Firebase console. The test account details are in our submission PDF; no passwords are stored in this repository.

## Firebase Setup

- The Firebase config files (`android/app/google-services.json`, `lib/firebase_options.dart`) are in the repository, so no extra setup is needed.
- Use an emulator image with Google Play.
- Firestore security rules are in `firestore.rules`. Deploy them with `firebase deploy --only firestore:rules --project catlas-cs310`.
- `tool/import_data.py` was a one-time seed script for the campus cats from our spreadsheet, the feeding stations and sample reports. It was run before the security rules were added and no longer works with them.

## Group Information

**Course:** CS310 Mobile Application Development  
**Group:** 13

### Members

- Rafet Ayvalı (31155)
- Batuhan Işık (33951)
- Alya Ayşe Arslan (34121)
