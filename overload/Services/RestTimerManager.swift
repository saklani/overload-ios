import Foundation
import UserNotifications
import Observation

@Observable
final class RestTimerManager {
    var isRunning = false
    var remainingSeconds: Int = 0
    var totalSeconds: Int = 90

    private var timer: Timer?
    private let notificationID = "restTimerNotification"

    func start(seconds: Int? = nil) {
        let duration = seconds ?? totalSeconds
        remainingSeconds = duration
        isRunning = true

        let content = UNMutableNotificationContent()
        content.title = "Rest Complete"
        content.body = "Time to start your next set!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(duration), repeats: false)
        let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.remainingSeconds > 0 {
                self.remainingSeconds -= 1
            } else {
                self.stop()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        remainingSeconds = 0
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
    }

    func addTime(_ seconds: Int) {
        remainingSeconds += seconds
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
        if remainingSeconds > 0 {
            let content = UNMutableNotificationContent()
            content.title = "Rest Complete"
            content.body = "Time to start your next set!"
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(remainingSeconds), repeats: false)
            let request = UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}
