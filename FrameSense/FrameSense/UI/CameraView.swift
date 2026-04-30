// FrameSense/FrameSense/UI/CameraView.swift

import SwiftUIs

struct CameraView: View {
    @EnvironmentObject private var cameraManager: CameraManager
    @EnvironmentObject private var visionManager: VisionManager
    @State private var showSuggestion: Bool = true
    @State private var isShowingSettings: Bool = false
    
    var body: some View {
        ZStack {
            // Camera Preview
            CameraPreview(cameraManager: cameraManager)
                .edgesIgnoringSafeArea(.all)
            
            // Composition Overlay
            if let analysis = visionManager.currentAnalysis {
                CompositionOverlayView(
                    evaluation: visionManager.ruleOfThirdsEvaluation,
                    imageSize: analysis.image.extent.size
                )
                .allowsHitTesting(false)
            }
            
            // Coaching Suggestion
            if showSuggestion,
               let evaluation = visionManager.ruleOfThirdsEvaluation,
               let suggestion = evaluation.suggestion {
                VStack {
                    Spacer()
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(suggestion.title)
                                .font(.headline)
                                .foregroundColor(.white)
                            Spacer()
                            Button(action: { showSuggestion = false }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.white)
                            }
                        }
                        Text(suggestion.message)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.7))
                    )
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
                .transition(.move(edge: .bottom))
                .animation(.spring(), value: showSuggestion)
            }
            
            // Top Controls
            VStack {
                HStack {
                    Button(action: { isShowingSettings = true }) {
                        Image(systemName: "gear")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.black.opacity(0.3)))
                    }
                    .padding(.leading)
                    
                    Spacer()
                }
                .padding(.top, 50)
                
                Spacer()
                
                // Bottom Controls
                HStack {
                    Spacer()
                    
                    // Capture Button
                    Button(action: {}) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 70, height: 70)
                            
                            if let score = visionManager.ruleOfThirdsEvaluation?.scoreContribution {
                                Circle()
                                    .trim(from: 0, to: CGFloat(score))
                                    .stroke(Color.blue, lineWidth: 4)
                                    .frame(width: 80, height: 80)
                            }
                        }
                    }
                    .padding(.bottom, 30)
                    
                    Spacer()
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            Text("Settings")
                .padding()
        }
    }
}

// MARK: - Preview
struct CameraView_Previews: PreviewProvider {
    static var previews: some View {
        CameraView()
            .environmentObject(CameraManager())
            .environmentObject(VisionManager())
            .environmentObject(ScoreEngine())
            .environmentObject(Coach())
    }
}


// FrameSense/FrameSense/UI/CompositionOverlayView.swift

import SwiftUI

struct CompositionOverlayView: View {
    let evaluation: RuleEvaluation?
    let imageSize: CGSize
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Rule of Thirds Grid
                drawGrid(in: geometry.size)
                
                // Subject and intersection visualization
                if let metadata = evaluation?.metadata as? RuleOfThirdsMetadata {
                    drawSubjectAndIntersection(metadata: metadata, in: geometry.size)
                }
                
                // Overall composition score
                drawScoreIndicator(in: geometry.size)
            }
        }
    }
    
    private func drawGrid(in size: CGSize) -> some View {
        Path { path in
            let width = size.width
            let height = size.height
            let thirdWidth = width / 3
            let thirdHeight = height / 3
            
            // Vertical lines
            path.move(to: CGPoint(x: thirdWidth, y: 0))
            path.addLine(to: CGPoint(x: thirdWidth, y: height))
            
            path.move(to: CGPoint(x: 2 * thirdWidth, y: 0))
            path.addLine(to: CGPoint(x: 2 * thirdWidth, y: height))
            
            // Horizontal lines
            path.move(to: CGPoint(x: 0, y: thirdHeight))
            path.addLine(to: CGPoint(x: width, y: thirdHeight))
            
            path.move(to: CGPoint(x: 0, y: 2 * thirdHeight))
            path.addLine(to: CGPoint(x: width, y: 2 * thirdHeight))
        }
        .stroke(Color.white.opacity(0.5), lineWidth: 1)
    }
    
    private func drawSubjectAndIntersection(metadata: RuleOfThirdsMetadata, in size: CGSize) -> some View {
        let subjectPoint = convertToView(point: metadata.subjectPosition, in: size)
        let intersectionPoint = convertToView(point: metadata.nearestIntersection, in: size)
        
        return ZStack {
            // Line connecting subject to intersection
            Path { path in
                path.move(to: subjectPoint)
                path.addLine(to: intersectionPoint)
            }
            .stroke(Color.yellow.opacity(0.7), lineWidth: 1)
            
            // Subject position
            Circle()
                .fill(Color.blue.opacity(0.7))
                .frame(width: 20, height: 20)
                .position(subjectPoint)
            
            // Nearest intersection
            Circle()
                .stroke(Color.green, lineWidth: 2)
                .frame(width: 30, height: 30)
                .position(intersectionPoint)
        }
    }
    
    private func drawScoreIndicator(in size: CGSize) -> some View {
        let score = evaluation?.scoreContribution ?? 0.0
        let color = score > 0.7 ? Color.green : (score > 0.4 ? Color.yellow : Color.red)
        
        return VStack {
            HStack {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 40, height: 40)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(score))
                        .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(score * 100))")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(16)
                Spacer()
            }
            Spacer()
        }
    }
    
    private func convertToView(point: CGPoint, in size: CGSize) -> CGPoint {
        return CGPoint(
            x: (point.x / imageSize.width) * size.width,
            y: size.height - (point.y / imageSize.height) * size.height
        )
    }
}

// MARK: - Preview
struct CompositionOverlayView_Previews: PreviewProvider {
    static var previews: some View {
        let metadata = RuleOfThirdsMetadata(
            subjectPosition: CGPoint(x: 400, y: 300),
            nearestIntersection: CGPoint(x: 320, y: 240),
            imageSize: CGSize(width: 1080, height: 1920)
        )
        
        let evaluation = RuleEvaluation(
            scoreContribution: 0.85,
            suggestion: nil,
            confidence: 0.9,
            metadata: metadata
        )
        
        return CompositionOverlayView(
            evaluation: evaluation,
            imageSize: CGSize(width: 1080, height: 1920)
        )
        .previewLayout(.fixed(width: 400, height: 800))
    }
}


// FrameSense/FrameSense/UI/CameraPreview.swift

import SwiftUI
import AVFoundation

struct CameraPreview: UIViewRepresentable {
    @ObservedObject var cameraManager: CameraManager
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: UIScreen.main.bounds)
        if let previewLayer = cameraManager.previewLayer {
            previewLayer.frame = view.bounds
            view.layer.addSublayer(previewLayer)
        }
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = cameraManager.previewLayer, previewLayer.superlayer != uiView.layer {
            previewLayer.frame = uiView.bounds
            uiView.layer.addSublayer(previewLayer)
        } else if let previewLayer = cameraManager.previewLayer {
            previewLayer.frame = uiView.bounds
        }
    }
}
