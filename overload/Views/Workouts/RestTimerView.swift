import SwiftUI

struct RestTimerView: View {
    @Bindable var timer: RestTimerManager

    private let presets = [30, 60, 90, 120, 180]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Rest Timer")
                    .font(.headline)
                Spacer()
                Button {
                    timer.stop()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            ZStack {
                Circle()
                    .stroke(Color(.systemGray4), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: timer.totalSeconds > 0 ? CGFloat(timer.remainingSeconds) / CGFloat(timer.totalSeconds) : 0)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: timer.remainingSeconds)

                VStack {
                    Text(formatTime(timer.remainingSeconds))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
            }
            .frame(width: 120, height: 120)

            HStack(spacing: 8) {
                ForEach(presets, id: \.self) { seconds in
                    Button {
                        timer.stop()
                        timer.start(seconds: seconds)
                    } label: {
                        Text(formatPreset(seconds))
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(.systemGray5), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 16) {
                Button {
                    timer.addTime(-15)
                } label: {
                    Label("15s", systemImage: "minus")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)

                Button {
                    timer.addTime(15)
                } label: {
                    Label("15s", systemImage: "plus")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }

    private func formatPreset(_ seconds: Int) -> String {
        if seconds >= 60 {
            let m = seconds / 60
            let s = seconds % 60
            return s > 0 ? "\(m):\(String(format: "%02d", s))" : "\(m)m"
        }
        return "\(seconds)s"
    }
}

#Preview {
    let timer = RestTimerManager()
    timer.isRunning = true
    timer.remainingSeconds = 67
    timer.totalSeconds = 90
    return RestTimerView(timer: timer)
        .padding()
}
