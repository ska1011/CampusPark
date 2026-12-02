//
//  ReminderManager.swift
//  CampusPark
//
//  Created by Shammah on 02/12/2026.
//

import Foundation
import UserNotifications

struct ReminderManager {

    static func scheduleReminder(
        minutes: Int,
        parkingArea: String,
        spotNumber: String
    ) {

        let center = UNUserNotificationCenter.current()

        center.requestAuthorization(options: [.alert, .sound, .badge]) {
            granted, error in

            if granted {

                let content = UNMutableNotificationContent()
                content.title = "CampusPark Reminder"
                content.body = "Your car is parked at \(parkingArea) - \(spotNumber)"
                content.sound = .default

                let trigger = UNTimeIntervalNotificationTrigger(
        timeInterval: TimeInterval(minutes * 60),
                    repeats: false
                )

                let request = UNNotificationRequest(
                    identifier: UUID().uuidString,
                    content: content,
                    trigger: trigger
                )

                center.add(request) { error in
                    if let error = error {
                        print("Notification error: \(error.localizedDescription)")
                    }
                }

            } else {
                print("Notification permission not granted.")
            }
        }
    }
}

