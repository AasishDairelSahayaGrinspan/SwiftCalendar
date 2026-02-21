//
//  VVSCalendarConstants.swift
//  Calendar
//
//  Created by Vishal on 9/15/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import Foundation
import UIKit

enum DaysOfWeekFormat {
    case singleLetter
    case threeLetters
    case fullName
}

enum MonthOfYear: String {
    case january = "January"
    case february = "February"
    case march = "March"
    case april = "April"
    case may = "May"
    case june = "June"
    case july = "July"
    case august = "August"
    case september = "September"
    case october = "October"
    case november = "November"
    case december = "December"
}

struct DateStructure {
    var day: Int
    var month: Int
    var year: Int

    init(day: Int, month: Int, year: Int) {
        self.day = day
        self.month = month
        self.year = year
    }

    static func areEqual(_ date1: DateStructure, date2: DateStructure) -> Bool {
        return date1.day == date2.day && date1.month == date2.month && date1.year == date2.year
    }

    static func isDateInBetween(_ middleDate: DateStructure, lowerDate: DateStructure, higherDate: DateStructure) -> Bool {
        let middleString = String(middleDate.year) + toDateString(middleDate.month) + toDateString(middleDate.day)
        let lowerString = String(lowerDate.year) + toDateString(lowerDate.month) + toDateString(lowerDate.day)
        let higherString = String(higherDate.year) + toDateString(higherDate.month) + toDateString(higherDate.day)

        if let middle = Int(middleString), let lower = Int(lowerString), let higher = Int(higherString) {
            return middle > lower && middle < higher
        }
        return false
    }

    static func toDateString(_ dateInt: Int) -> String {
        let dateStringInitial = String(dateInt)
        return dateStringInitial.count < 2 ? "0" + dateStringInitial : dateStringInitial
    }

    func getNextDay() -> DateStructure {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let dateNS = formatter.date(from: "\(self.year)-\(self.month)-\(self.day)") else {
            return self
        }
        let cal = Foundation.Calendar.current
        guard let nextDay = cal.date(byAdding: .day, value: 1, to: dateNS) else {
            return self
        }
        return nextDay.stripAttributes().convertToDateStructure()
    }

    func getPreviousDay() -> DateStructure {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let dateNS = formatter.date(from: "\(self.year)-\(self.month)-\(self.day)") else {
            return self
        }
        let cal = Foundation.Calendar.current
        guard let previousDay = cal.date(byAdding: .day, value: -1, to: dateNS) else {
            return self
        }
        return previousDay.stripAttributes().convertToDateStructure()
    }

    func getNSDate() -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        return formatter.date(from: "\(self.year)-\(self.month)-\(self.day)") ?? Date()
    }

    func getUTCNSDate() -> TimeInterval {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: "\(self.year)-\(self.month)-\(self.day)") else {
            return 0
        }
        return date.timeIntervalSince1970 * 1000
    }

    func getUTCEndNSDate() -> TimeInterval {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        guard let date = formatter.date(from: "\(self.year)-\(self.month)-\(self.day) 23:59:59") else {
            return 0
        }
        return date.timeIntervalSince1970 * 1000
    }

    func getTZOffset() -> Double {
        let localFormatter = DateFormatter()
        localFormatter.dateFormat = "yyyy-MM-dd"
        localFormatter.timeZone = TimeZone.current
        guard let refDate = localFormatter.date(from: "1970-01-01") else { return 0 }
        return -1 * refDate.timeIntervalSince1970
    }
}

struct MonthYearStructure {
    var fromMonth: Int
    var fromMonthName: String
    var fromYear: Int
    var toMonth: Int
    var toMonthName: String
    var toYear: Int
}

let monthDictionary = [1: "January", 2: "February", 3: "March", 4: "April", 5: "May", 6: "June", 7: "July", 8: "August", 9: "September", 10: "October", 11: "November", 12: "December"]
let defaultFrameForCalendar = CGRect(x: 0, y: 0, width: 375, height: 299)
let defaultFontForCalendar = UIFont.systemFont(ofSize: 12)

struct EventHighlightStruct {
    var eventDate: Date
    var highlightType: EventType

    init(eventDate: Date, highlightType: EventType) {
        self.eventDate = eventDate
        self.highlightType = highlightType
    }
}

struct ContinuousEventStruct {
    var startDate: Date
    var endDate: Date

    var isSingleDayEvent: Bool {
        let cal = Foundation.Calendar.current
        return cal.isDate(startDate, inSameDayAs: endDate)
    }

    init(startDate: Date, endDate: Date) {
        self.startDate = startDate
        self.endDate = endDate
    }
}

struct ContinuousEventsSplitStruct {
    var startDate: DateStructure
    var endDate: DateStructure
    var isSingleDayEvent: Bool {
        return DateStructure.areEqual(startDate, date2: endDate)
    }

    init(continuousEvent: ContinuousEventStruct) {
        startDate = ContinuousEventsSplitStruct.convertDate(continuousEvent.startDate)
        endDate = ContinuousEventsSplitStruct.convertDate(continuousEvent.endDate)
    }

    static func convertDate(_ date: Date) -> DateStructure {
        let cal = Foundation.Calendar.current
        let components = cal.dateComponents([.year, .month, .day], from: date)
        return DateStructure(day: components.day!, month: components.month!, year: components.year!)
    }
}

enum ContinuousEventHighlightType {
    case startDate
    case intermediateDate
    case endDate
}

enum CalendarType {
    case elaborateVertical
    case simpleDateSelection
    case calendarFeed
    case simpleHorizontal
}

enum StringType {
    case ThreeLetterAllUpper
    case FullAllUpper
    case ThreeLetterAllButFirstLower
    case FullAllButFirstLower
}

enum EventType {
    case ConfirmedEvent
    case UnconfirmedEvent
    case StartUnavailable
    case EndUnavailable
    case IntermediateUnavailable
    case SingleDayUnavailable
    case CancelledDay
}

enum MonthPosition {
    case leftExtreme
    case middle
    case rightExtreme
}

extension Date {

    func convertToDateStructure() -> DateStructure {
        let cal = Foundation.Calendar.current
        let components = cal.dateComponents([.year, .month, .day], from: self)
        return DateStructure(day: components.day!, month: components.month!, year: components.year!)
    }

    func stripAttributes() -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: self)
        return formatter.date(from: dateString) ?? self
    }

    func getNextDay() -> Date {
        let cal = Foundation.Calendar.current
        return (cal.date(byAdding: .day, value: 1, to: self) ?? self).stripAttributes()
    }
}

extension CGPoint {

    func addPoint(_ point: CGPoint) -> CGPoint {
        return CGPoint(x: self.x + point.x, y: self.y + point.y)
    }
}
