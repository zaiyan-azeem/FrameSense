// FrameSense/FrameSense/FrameSenseApp.swift

import SwiftUI

@main
struct FrameSenseApp: App {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var visionManager = VisionManager()
    @StateObject private var scoreEngine = ScoreEngine()
    @StateObject private var coach = Coach()
    
    var body: some Scene {
        WindowGroup {
            CameraView()
                .environmentObject(cameraManager)
                .environmentObject(visionManager)
                .environmentObject(scoreEngine)
                .environmentObject(coach)
                .onAppear {
                    cameraManager.startSession()
                }
                .onDisappear {
                    cameraManager.stopSession()
                }
        }
    }
}
