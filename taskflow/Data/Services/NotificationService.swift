//
//  NotificationService.swift
//  taskflow
//
//  A small wrapper around UNUserNotificationCenter used to
//  schedule local reminders for important (high‑priority) items.
//

import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {}
    
    /// Requests permission to show alerts, play sounds and badge the app icon.
    /// It is expected to be called once during app launch.
    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            } else {
                print("Notification authorization granted: \(granted)")
            }
        }
    }
    
    /// Schedules a simple local notification for a high‑priority transaction.
    /// For demo purposes, the fire date is based on the transaction date
    /// if it is in the future; otherwise, the notification is not scheduled.
    func scheduleReminder(for transaction: Transaction) {
        guard transaction.priority == .high else { return }
        
        let fireDate = transaction.date
        if fireDate <= Date() {
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Important transaction"
        content.body = transaction.description
        content.sound = .default
        
        let triggerDate = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: transaction.id,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error.localizedDescription)")
            }
        }
    }
    
    /// Cancels a previously scheduled notification for a given transaction id.
    func cancelReminder(forTransactionId id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }
}

