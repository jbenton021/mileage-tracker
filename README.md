# MileageTracker

Automatic business mileage tracking for iOS.

## Requirements

- Xcode 15+
- iOS 17.0+
- Swift 5.9+

## Setup

1. Clone the repo
`git clone https://github.com/yourusername/MileageTracker.git`
2. Open `MileageTracker.xcodeproj` in Xcode
3. Select your development team:
- Click the project in the navigator
- Target → Signing & Capabilities
- Change "Team" to your Apple ID
4. Build & Run (Cmd + R)

## Testing in Simulator

To simulate driving:
- In the Simulator menu: Features → Location → Freeway Drive

## Permissions

The app requires:
- Location (Always) — for automatic trip detection
- Motion & Fitness — for driving activity detection
