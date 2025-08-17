import SwiftUI

struct PlayerView: View {
    @StateObject var viewModel: PlayerViewModel
    @State private var displayedProgress: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            VStack {
                Spacer()
                
                if viewModel.isCompleted {
                    VStack(spacing: 20) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.yellow)
                        
                        Text("Тренировка завершена!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text(motivationalMessage)
                            .font(.title2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Начать заново") {
                            viewModel.stop()
                        }
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                } else if viewModel.isCountdown {
                    VStack( spacing: 30) {
                        Text("Приготовьтесь!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("\(viewModel.countdownSeconds)")
                            .font(.system(size: 120, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                            .scaleEffect(viewModel.countdownSeconds <= 5 ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: viewModel.countdownSeconds)
                        
                        Text("Тренировка начнется через")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                } else if viewModel.sequence.steps.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "timer")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Нет шагов для воспроизведения")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                } else {
                    VStack(spacing: 40) {
                        VStack(spacing: 20) {
                            Text(viewModel.sequence.steps[viewModel.currentStepIndex].title.isEmpty ? "Шаг \(viewModel.currentStepIndex + 1)" : viewModel.sequence.steps[viewModel.currentStepIndex].title)
                                .font(.title)
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.center)
                                .foregroundColor(Color(hex: viewModel.sequence.steps[viewModel.currentStepIndex].colorHex))
                            
                            Text(timeString(from: viewModel.remainingSeconds))
                                .font(.system(size: 80, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        
                        VStack(spacing: 20) {
                            GeometryReader { progressGeometry in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 8)
                                    
                                    Capsule()
                                        .fill(Color(hex: viewModel.sequence.steps[viewModel.currentStepIndex].colorHex))
                                        .frame(width: progressGeometry.size.width * displayedProgress, height: 8)
                                        .animation(.easeInOut(duration: 1), value: displayedProgress)
                                }
                            }
                            .frame(height: 8)
                            .padding(.horizontal)
                            
                            HStack(spacing: 15) {
                                ForEach(0..<viewModel.sequence.steps.count, id: \.self) { index in
                                    Circle()
                                        .fill(index == viewModel.currentStepIndex ? Color(hex: viewModel.sequence.steps[index].colorHex) : Color.gray.opacity(0.3))
                                        .frame(width: 12, height: 12)
                                        .scaleEffect(index == viewModel.currentStepIndex ? 1.2 : 1.0)
                                        .animation(.easeInOut(duration: 0.3), value: viewModel.currentStepIndex)
                                }
                            }
                        }
                        
                        HStack(spacing: 40) {
                            Button(action: viewModel.backToPrevious) {
                                Image(systemName: "backward.fill")
                                    .font(.title)
                                    .foregroundColor(.blue)
                            }
                            .disabled(viewModel.currentStepIndex == 0)
                            
                            Button(action: viewModel.isRunning ? viewModel.pause : viewModel.start) {
                                Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                                    .font(.title)
                                    .foregroundColor(.blue)
                            }
                            
                            Button(action: viewModel.skipToNext) {
                                Image(systemName: "forward.fill")
                                    .font(.title)
                                    .foregroundColor(.blue)
                            }
                            .disabled(viewModel.currentStepIndex == viewModel.sequence.steps.count - 1)
                        }
                        .padding(.top, 20)
                    }
                    .padding()
                }
                
                Spacer()
            }
        }
        .navigationTitle(viewModel.sequence.name.isEmpty ? "Тренировка" : viewModel.sequence.name)
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .bottom)
        .onChange(of: viewModel.remainingSeconds) { _, newValue in
            let progress = 1.0 - (Double(newValue) / Double(viewModel.sequence.steps[viewModel.currentStepIndex].durationSeconds))
            displayedProgress = progress
        }
        .onChange(of: viewModel.currentStepIndex) { _, _ in
            withAnimation(nil) {
                displayedProgress = 0
            }
            DispatchQueue.main.async {
                displayedProgress = viewModel.currentProgress()
            }
        }
    }
    
    private var motivationalMessage: String {
        let messages = [
            "Отличная работа! Вы справились!",
            "Поздравляем с завершением тренировки!",
            "Вы молодец! Продолжайте в том же духе!",
            "Тренировка завершена успешно!",
            "Отличный результат! Гордитесь собой!"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

extension PlayerViewModel {
    func currentProgress() -> Double {
        guard !sequence.steps.isEmpty else { return 0 }
        let step = sequence.steps[currentStepIndex]
        return 1.0 - (Double(remainingSeconds) / Double(step.durationSeconds))
    }
}


