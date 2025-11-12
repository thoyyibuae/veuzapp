# veuzapp

# Advanced Location Tracking System

A Flutter application for continuous location tracking with offline capabilities and Firebase synchronization.

## Features

- Multi-session tracking
- Background & terminated state tracking
- Offline storage with SQLite
- Firebase Firestore synchronization
- Google Maps visualization
- Modern animated UI
- Dark/Light theme support

## Setup Instructions

### 1. Requirements

- Flutter SDK 3.0+
- Android Studio/VSCode
- Firebase Project
- Google Maps API Key

### 2. Firebase Setup

1. Create a new Firebase project
2. Enable Firestore Database
3. Add Android app to Firebase project
4. Download google-services.json to "android/app/"

### 3. Google Maps Setup

1. Enable Google Maps SDK for Android
2. Generate API key
3. Add API key to AndroidManifest.xml

### 4. Installation

///comments
flutter pub get
flutter run


### Permissions 

    "android.permission.INTERNET" 
    "android.permission.ACCESS_FINE_LOCATION"
    "android.permission.ACCESS_COARSE_LOCATION" 
    "android.permission.FOREGROUND_SERVICE" 
    "android.permission.WAKE_LOCK" 


Features of this `MapScreen`:
Google Maps Integration: Full Google Maps functionality with custom styling using google map api key.

Route Visualization: Draws polylines for session routes with smooth curves

Custom Markers: Start (green) and end (red) markers with labels

Session Management: Dialog to select and view different sessions

Real-time Tracking: Live tracking indicator when session is active

Auto-fit Routes: Automatically zooms to show entire route

Current Location: Button to center map on current location

Loading States: Proper loading indicators and error handling

Responsive Design: Works well on different screen sizes

Theme Integration: Follows app theme (light/dark mode)

Key Functionality:
Session Selection: Users can choose which tracking session to display

Route Display: Shows the complete path taken during a session

Interactive Markers: Click markers for session information

Smooth Animations: Camera movements and state transitions

Offline Support: Works with locally stored session data

Performance: Efficient rendering of routes and markers

Getting Google Maps API Key:
Go to Google Cloud Console

Create a new project or select existing one

Enable "Maps SDK for Android" and "Maps SDK for iOS"

Create credentials (API key)

Restrict the API key to your app's package name

This MapScreen provides a professional, feature-rich mapping interface that meets all the requirements for route visualization and session management.


