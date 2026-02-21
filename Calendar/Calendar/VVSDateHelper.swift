//
//  DateHelper.swift
//  Calendar
//
//  Created by Vishal on 9/15/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import UIKit

class DateHelper: NSObject {

    static func getMaxDays(_ year: Int, month: Int) -> Int {
        switch month {
        case 1: return 31
        case 2: return DateHelper.leapCheck(year)
        case 3: return 31
        case 4: return 30
        case 5: return 31
        case 6: return 30
        case 7: return 31
        case 8: return 31
        case 9: return 30
        case 10: return 31
        case 11: return 30
        case 12: return 31
        default: return 0
        }
    }

    static func getMonthString(_ month: Int, stringType: StringType) -> String {
        let monthString: String
        switch month {
        case 1: monthString = "January"
        case 2: monthString = "February"
        case 3: monthString = "March"
        case 4: monthString = "April"
        case 5: monthString = "May"
        case 6: monthString = "June"
        case 7: monthString = "July"
        case 8: monthString = "August"
        case 9: monthString = "September"
        case 10: monthString = "October"
        case 11: monthString = "November"
        case 12: monthString = "December"
        default: monthString = "Wrong"
        }
        switch stringType {
        case .FullAllButFirstLower:
            return monthString
        case .FullAllUpper:
            return monthString.uppercased()
        case .ThreeLetterAllButFirstLower:
            return String(monthString.prefix(3))
        case .ThreeLetterAllUpper:
            return String(monthString.prefix(3)).uppercased()
        }
    }

    static func leapCheck(_ year: Int) -> Int {
        if year % 4 == 0 {
            if year % 100 == 0 {
                return year % 400 == 0 ? 29 : 28
            }
            return 29
        }
        return 28
    }

    static func getDate() -> DateStructure {
        let cal = Foundation.Calendar.current
        let now = Date()
        let components = cal.dateComponents([.year, .month, .day], from: now)
        return DateStructure(day: components.day!, month: components.month!, year: components.year!)
    }

    static func getDayOfWeek(_ today: String) -> Int? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let todayDate = formatter.date(from: today) {
            let myCalendar = Foundation.Calendar(identifier: .gregorian)
            return myCalendar.component(.weekday, from: todayDate)
        }
        return nil
    }

    static func getDayOfWeek(_ today: Date) -> Int {
        let myCalendar = Foundation.Calendar(identifier: .gregorian)
        return myCalendar.component(.weekday, from: today)
    }

    static func localTimeZoneOffset() -> Int {
        return TimeZone.current.secondsFromGMT()
    }
}
