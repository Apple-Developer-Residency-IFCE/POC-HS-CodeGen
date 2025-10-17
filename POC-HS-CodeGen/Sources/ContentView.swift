import SwiftUI
import HandSuite
import RealityKit

public struct ContentView: View {
    var tracker = HandSuiteTools.Tracker()
    let coreanHeart: HandSuiteTools.HandGesture
    let thumbsUpGesture: HandSuiteTools.HandGesture
    @State var coreanHeartRecognition: Bool = false
    @State private var gestureImplementationCode: String
    
    init() {
        // Caso .hand
        let thumbDesc = HandSuiteTools.FingerDescription(name: .thumb, curlness: 0, state: .straight, direction: .back)
        let indexDesc = HandSuiteTools.FingerDescription(name: .index, curlness: 0.8, state: .curl, direction: .left)
        
        let jointComparinson = HandSuiteTools.JointComparison(
            firstFinger: .thumb,
            firstJoint: .tip,
            secondFinger: .index,
            secondJoint: .tip,
            constraint: .lessThanOrEqualTo(0.1)
        )
        
        self.coreanHeart = HandSuiteTools.HandGesture(
            Set([thumbDesc, indexDesc]),
            jointComparisons: [jointComparinson]
        )
        
        // Caso .finger
        let thumbUpDesc = HandSuiteTools.FingerDescription(
            name: .thumb,
            curlness: 0.0,
            state: .straight,
            direction: .up
        )
                
        self.thumbsUpGesture = HandSuiteTools.HandGesture(
            chirality: .left,
            direction: .front,
            Set([thumbUpDesc])
        )
        
        let teste = HandSuiteTools.HandGesture([])
        
        self.gestureImplementationCode = ""
        
        // Caso .steps -> A ser implementado
    }
    
    private func generateGestureCode(from gesture: HandSuiteTools.HandGesture) -> String {
        let gestureDescription = gesture.description
        
        switch gestureDescription {
        case .hand(let fingerDescriptions, let jointComparisons):
            return generateHandGestureCode(
                fingerDescriptions: fingerDescriptions,
                jointComparisons: jointComparisons,
                chirality: gesture.chirality,
                direction: gesture.direction
            )
        case .finger(let fingerDescription):
            return generateFingerGestureCode(fingerDescription: fingerDescription)
        case .steps(let gestureSteps):
            return generateStepsGestureCode(gestureSteps: gestureSteps)
        @unknown default:
            print("Type of gesture not recognized yet.")
            return ""
        }
    }
        
    private func generateHandGestureCode(
        fingerDescriptions: Set<HandSuiteTools.FingerDescription>,
        jointComparisons: [HandSuiteTools.JointComparison],
        chirality: HandSuiteTools.Chirality,
        direction: HandSuiteTools.Direction
    ) -> String {
        var code = ""
        
        // Gerar código para FingerDescriptions
        let fingerDescArray = Array(fingerDescriptions)
        for (index, fingerDesc) in fingerDescArray.enumerated() {
            let variableName = "\(fingerDesc.name)Desc"
            code += "let \(variableName) = HandSuiteTools.FingerDescription(\n"
            code += "    name: .\(fingerDesc.name),\n"
            code += "    curlness: \(fingerDesc.curlness),\n"
            code += "    state: .\(fingerDesc.state),\n"
            code += "    direction: .\(fingerDesc.direction)\n"
            code += ")\n"
            if index < fingerDescArray.count - 1 {
                code += "\n"
            }
        }
        
        // Gerar código para JointComparisons
        if !jointComparisons.isEmpty {
            code += "\n"
            for (index, jointComp) in jointComparisons.enumerated() {
                code += "let jointComparison\(index + 1) = HandSuiteTools.JointComparison(\n"
                code += "    firstFinger: .\(jointComp.firstFinger),\n"
                code += "    firstJoint: .\(jointComp.firstJoint),\n"
                code += "    secondFinger: .\(jointComp.secondFinger),\n"
                code += "    secondJoint: .\(jointComp.secondJoint),\n"
                code += "    constraint: .\(jointComp.constraint)\n"
                code += ")\n"
                if index < jointComparisons.count - 1 {
                    code += "\n"
                }
            }
        }
        
        // Gerar código final do HandGesture
        code += "\n"
        code += "let gesture = HandSuiteTools.HandGesture(\n"
        
        // Adicionar chirality se não for .either
        if chirality != .either {
            code += "    chirality: .\(chirality),\n"
        }
        
        // Adicionar direction se não for .any
        if direction != .any {
            code += "    direction: .\(direction),\n"
        }
        
        // Adicionar fingerDescriptions
        let fingerVariables = fingerDescArray.map { "\($0.name)Desc" }.joined(separator: ", ")
        code += "    Set([\(fingerVariables)])"
        
        // Adicionar jointComparisons se existirem
        if !jointComparisons.isEmpty {
            let jointVariables = (1...jointComparisons.count).map { "jointComparison\($0)" }.joined(separator: ", ")
            code += ",\n    jointComparisons: [\(jointVariables)]"
        }
        
        code += "\n)"
        
        return code
    }
        
    private func generateFingerGestureCode(fingerDescription: HandSuiteTools.FingerDescription) -> String {
        var code = ""
        code += "let fingerDesc = HandSuiteTools.FingerDescription(\n"
        code += "    name: .\(fingerDescription.name),\n"
        code += "    curlness: \(fingerDescription.curlness),\n"
        code += "    state: .\(fingerDescription.state),\n"
        code += "    direction: .\(fingerDescription.direction)\n"
        code += ")\n\n"
        code += "let gesture = HandSuiteTools.HandGesture(fingerDesc)"
        return code
    }
      
    // Aperfeiçoar geração de código para gestos com passos
    private func generateStepsGestureCode(gestureSteps: [HandSuiteTools.GestureStepDescription]) -> String {
        var code = ""
        code += "// Gesture with multiple steps\n"
        for (index, step) in gestureSteps.enumerated() {
            code += "let step\(index + 1) = // Step configuration needed\n"
        }
        code += "\nlet gesture = HandSuiteTools.HandGesture(steps: [/* steps array */])"
        return code
    }

    
    public var body: some View {
        RealityView { content in
            
        } update: { _ in
            Task {
                tracker.processGestures()
            }

            if coreanHeart.wasRecognized {
                Task { @MainActor in
                    coreanHeartRecognition = true
                    gestureImplementationCode = generateGestureCode(from: coreanHeart)
                }
            }
        }
        .ignoresSafeArea()

        VStack {
            Text(coreanHeartRecognition ? "Instruções para o coração coreano abaixo" : "Faça o gesto de Coração Coreano")
                .font(.extraLargeTitle)
                .padding()

            if coreanHeartRecognition {
                ScrollView {
                    Text(gestureImplementationCode)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(.ultraThinMaterial)
                .cornerRadius(10)
                .padding()
            } else {
                Text("Aguardando reconhecimento...")
                    .font(.largeTitle)
                    .foregroundColor(.secondary)
                    .padding()
            }
            Spacer()
        }
        .padding()
        .task {
            await tracker.requestAuthorization()
            await tracker.track()
            await MainActor.run {
                tracker.install(gesture: coreanHeart)
            }
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
