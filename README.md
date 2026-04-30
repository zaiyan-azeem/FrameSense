# FrameSense - Real-time Photography Coach

An iOS application that provides real-time feedback on photo composition, lighting, and stability.

## Features
- Real-time camera feed with composition analysis
- Rule of Thirds visualization
- Subject tracking with temporal smoothing
- Composition scoring and suggestions
- Night mode advisor

## Requirements
- iOS 16.0+
- Xcode 14.0+
- Swift 5.7+

## Installation
1. Clone the repository
2. Open `FrameSense.xcodeproj` in Xcode
3. Build and run on a device or simulator

## Architecture
- **Camera Layer**: AVFoundation-based camera management
- **Vision Layer**: Real-time image analysis using Vision framework
- **Scoring Engine**: Evaluates composition, lighting, and stability
- **Coaching System**: Provides actionable feedback
- **UI Layer**: Clean, minimal interface with real-time feedback
