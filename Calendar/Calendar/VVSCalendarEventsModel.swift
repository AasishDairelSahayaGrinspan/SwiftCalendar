//
//  VVSCalendarEventsModel.swift
//  Calendar
//
//  Created by Vishal on 10/16/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import UIKit

class CalendarEventsModel: NSObject {

    var events = [EventHighlightStruct]()
    var continuousEvents = [ContinuousEventStruct]()
    var continuousEventsFormatted = [ContinuousEventsSplitStruct]()

    var initialEvents = [Int: [Int: [Int: EventType]]]()
    var formattedEvents = [Int: [Int: [Int: EventType]]]()

    func formatEvents(_ circularEvents: [EventHighlightStruct], continuousEvents: [ContinuousEventStruct]) {
        self.events = circularEvents
        self.continuousEvents = continuousEvents
        for contEvents in self.continuousEvents {
            self.continuousEventsFormatted.append(ContinuousEventsSplitStruct(continuousEvent: contEvents))
        }

        for event in events {
            let eventDate = event.eventDate.convertToDateStructure()
            insertEvent(year: eventDate.year, month: eventDate.month, day: eventDate.day, type: event.highlightType)
        }

        for contEvents in continuousEvents {
            let startDate = contEvents.startDate.stripAttributes()
            let endDate = contEvents.endDate.stripAttributes()

            if DateStructure.areEqual(startDate.convertToDateStructure(), date2: endDate.convertToDateStructure()) {
                let ds = startDate.convertToDateStructure()
                insertEvent(year: ds.year, month: ds.month, day: ds.day, type: .SingleDayUnavailable)
            } else {
                // Guard against infinite loop: ensure startDate <= endDate
                guard startDate <= endDate else { continue }

                var movingDate = startDate
                while movingDate < endDate {
                    let movingEvent: EventType
                    if movingDate == startDate {
                        movingEvent = .StartUnavailable
                    } else {
                        movingEvent = .IntermediateUnavailable
                    }

                    let movingDateFormatted = movingDate.convertToDateStructure()
                    insertEvent(year: movingDateFormatted.year, month: movingDateFormatted.month, day: movingDateFormatted.day, type: movingEvent)

                    let cal = Foundation.Calendar.current
                    guard let next = cal.date(byAdding: .day, value: 1, to: movingDate) else { break }
                    movingDate = next.stripAttributes()
                }
                let endDateFormatted = endDate.convertToDateStructure()
                insertEvent(year: endDateFormatted.year, month: endDateFormatted.month, day: endDateFormatted.day, type: .EndUnavailable)
            }
        }

        manageMismatchedUnavailability()
        manageWeekWiseUnavailability()
        manageMonthWiseUnavailability()
        initialEvents = formattedEvents
    }

    // MARK: - Helper to insert event into nested dictionary

    private func insertEvent(year: Int, month: Int, day: Int, type: EventType) {
        if formattedEvents[year] != nil {
            if formattedEvents[year]![month] != nil {
                formattedEvents[year]![month]![day] = type
            } else {
                formattedEvents[year]![month] = [day: type]
            }
        } else {
            formattedEvents[year] = [month: [day: type]]
        }
    }

    // MARK: - Unavailability management

    private func manageMismatchedUnavailability() {
        let yearOrderedArray = formattedEvents.sorted { $0.key < $1.key }
        for (year, monthStructure) in yearOrderedArray {
            for (month, dayStructure) in monthStructure {
                var previousEnd: (day: Int, eventType: EventType) = (-2, .EndUnavailable)
                let dayStructArray = dayStructure.sorted { $0.key < $1.key }
                for (day, eventType) in dayStructArray {
                    if (day - previousEnd.day) == 1 {
                        if eventType == .StartUnavailable {
                            if previousEnd.eventType == .EndUnavailable {
                                formattedEvents[year]![month]![previousEnd.day] = .IntermediateUnavailable
                            } else if previousEnd.eventType == .SingleDayUnavailable {
                                formattedEvents[year]![month]![previousEnd.day] = .StartUnavailable
                            }
                            formattedEvents[year]![month]![day] = .IntermediateUnavailable
                        } else if eventType == .SingleDayUnavailable {
                            if let nextDayEvent = formattedEvents[year]?[month]?[day + 1] {
                                if previousEnd.eventType == .EndUnavailable || nextDayEvent == .StartUnavailable {
                                    formattedEvents[year]![month]![previousEnd.day] = .IntermediateUnavailable
                                    formattedEvents[year]![month]![day] = .IntermediateUnavailable
                                    formattedEvents[year]![month]![day + 1] = .IntermediateUnavailable
                                }
                            } else if previousEnd.eventType == .EndUnavailable {
                                formattedEvents[year]![month]![previousEnd.day] = .IntermediateUnavailable
                                formattedEvents[year]![month]![day] = .EndUnavailable
                            } else if previousEnd.eventType == .SingleDayUnavailable {
                                formattedEvents[year]![month]![previousEnd.day] = .StartUnavailable
                                formattedEvents[year]![month]![day] = .EndUnavailable
                            }
                        }
                    }

                    if eventType == .EndUnavailable || eventType == .SingleDayUnavailable {
                        previousEnd = (day, formattedEvents[year]![month]![day]!)
                    }
                }
            }
        }
    }

    private func manageWeekWiseUnavailability() {
        let yearOrderedArray = formattedEvents.sorted { $0.key < $1.key }
        for (year, monthStructure) in yearOrderedArray {
            for (month, dayStructure) in monthStructure {
                var previousSaturday: (day: Int, eventType: EventType) = (-2, .EndUnavailable)
                let dayStructArray = dayStructure.sorted { $0.key < $1.key }
                for (day, eventType) in dayStructArray {
                    let date = DateStructure(day: day, month: month, year: year).getNSDate()
                    let weekDay = DateHelper.getDayOfWeek(date)
                    if weekDay == 1 {
                        if eventType == .EndUnavailable {
                            if previousSaturday.eventType == .IntermediateUnavailable {
                                formattedEvents[year]![month]![previousSaturday.day] = .EndUnavailable
                            } else if previousSaturday.eventType == .StartUnavailable {
                                formattedEvents[year]![month]![previousSaturday.day] = .SingleDayUnavailable
                            }
                            formattedEvents[year]![month]![day] = .SingleDayUnavailable
                        } else if eventType == .IntermediateUnavailable {
                            if previousSaturday.eventType == .IntermediateUnavailable {
                                formattedEvents[year]![month]![previousSaturday.day] = .EndUnavailable
                            } else if previousSaturday.eventType == .StartUnavailable {
                                formattedEvents[year]![month]![previousSaturday.day] = .SingleDayUnavailable
                            }
                            formattedEvents[year]![month]![day] = .StartUnavailable
                        }
                    }
                    if weekDay == 7 {
                        previousSaturday = (day, eventType)
                    }
                }
            }
        }
    }

    private func manageMonthWiseUnavailability() {
        let yearOrderedArray = formattedEvents.sorted { $0.key < $1.key }
        for (year, monthStructure) in yearOrderedArray {
            let monthOrderedArray = monthStructure.sorted { $0.key < $1.key }
            for (month, dayStructure) in monthOrderedArray {
                let daysOrderedArray = dayStructure.sorted { $0.key < $1.key }
                for (day, eventType) in daysOrderedArray {
                    let lastDay = DateHelper.getMaxDays(year, month: month)
                    if day == lastDay {
                        if eventType == .IntermediateUnavailable {
                            formattedEvents[year]![month]![day] = .EndUnavailable
                        } else if eventType == .StartUnavailable {
                            formattedEvents[year]![month]![day] = .SingleDayUnavailable
                        }
                    } else if day == 1 {
                        if eventType == .IntermediateUnavailable {
                            formattedEvents[year]![month]![day] = .StartUnavailable
                        } else if eventType == .EndUnavailable {
                            formattedEvents[year]![month]![day] = .SingleDayUnavailable
                        }
                    }
                }
            }
        }
    }

    // MARK: - Query

    func getEventTypeForDate(_ dateStruct: DateStructure) -> EventType? {
        return self.formattedEvents[dateStruct.year]?[dateStruct.month]?[dateStruct.day]
    }

    // MARK: - Save

    func saveAllEvents() -> [[[String: Double]]] {
        var arrayOfMonths = [(DateStructure, [[String: Double]])]()
        let yearOrderedArray = formattedEvents.sorted { $0.key < $1.key }
        for (year, monthsDictionary) in yearOrderedArray {
            let monthOrderedArray = monthsDictionary.sorted { $0.key < $1.key }
            for (month, daysDictionary) in monthOrderedArray {
                let dayOrderedArray = daysDictionary.sorted { $0.key < $1.key }
                var thisMonthDictionary = [[String: Double]]()
                let thisMonthDateStructure = DateStructure(day: 1, month: month, year: year)
                var tempArray = [Double]()
                for (day, event) in dayOrderedArray {
                    if event == .SingleDayUnavailable {
                        let startDate = DateStructure(day: day, month: month, year: year).getUTCNSDate()
                        let endDate = DateStructure(day: day, month: month, year: year).getUTCEndNSDate()
                        thisMonthDictionary.append(["from": startDate, "to": endDate])
                    } else if event == .StartUnavailable {
                        let date = DateStructure(day: day, month: month, year: year).getUTCNSDate()
                        tempArray.append(date)
                    } else if event == .EndUnavailable {
                        let date = DateStructure(day: day, month: month, year: year).getUTCEndNSDate()
                        tempArray.append(date)
                        if tempArray.count >= 2 {
                            thisMonthDictionary.append(["from": tempArray[0], "to": tempArray[1]])
                        }
                        tempArray = []
                    }
                }
                if thisMonthDictionary.count > 0 {
                    arrayOfMonths.append((thisMonthDateStructure, thisMonthDictionary))
                }
            }
        }

        return manageTimeZoneChanges(arrayOfMonths)
    }

    private func manageTimeZoneChanges(_ eventsStructure: [(DateStructure, [[String: Double]])]) -> [[[String: Double]]] {
        var eventsData = eventsStructure
        var indexToRemove = [(Int, Int)]()
        var arrayOfDatesToReorder = [Double]()
        for indexOfMonth in 0..<eventsData.count {
            let (dateStructure, events) = eventsData[indexOfMonth]
            for indexOfEvent in 0..<events.count {
                let continuousEvent = events[indexOfEvent]
                let fromDate = continuousEvent["from"]!
                let toDate = continuousEvent["to"]!

                let fromDateStructure = getUTCDateStructureFor(fromDate / 1000)
                let toDateStructure = getUTCDateStructureFor(toDate / 1000)

                if fromDateStructure.month != dateStructure.month || fromDateStructure.year != dateStructure.year {
                    if fromDate == toDate {
                        indexToRemove.append((indexOfMonth, indexOfEvent))
                    } else {
                        eventsData[indexOfMonth].1[indexOfEvent]["from"] = getNextDayTimestamp(fromDate)
                    }
                    arrayOfDatesToReorder.append(fromDate)
                }
                if toDateStructure.month != dateStructure.month || toDateStructure.year != dateStructure.year {
                    if fromDate == toDate {
                        indexToRemove.append((indexOfMonth, indexOfEvent))
                    } else {
                        eventsData[indexOfMonth].1[indexOfEvent]["to"] = getPreviousDayTimestamp(fromDate)
                    }
                    arrayOfDatesToReorder.append(fromDate)
                }
            }
        }

        // Remove in reverse order to preserve indices
        let sortedIndicesToRemove = indexToRemove.sorted { ($0.0, $0.1) > ($1.0, $1.1) }
        for (monthIndex, eventIndex) in sortedIndicesToRemove {
            if monthIndex < eventsData.count && eventIndex < eventsData[monthIndex].1.count {
                eventsData[monthIndex].1.remove(at: eventIndex)
            }
        }

        for date in arrayOfDatesToReorder {
            let dateStructureToReorder = getUTCDateStructureFor(date / 1000)
            var isDataSet = false
            for indexOfMonth in 0..<eventsData.count {
                let (dateStructure, _) = eventsData[indexOfMonth]
                if dateStructure.month == dateStructureToReorder.month && dateStructure.year == dateStructureToReorder.year {
                    eventsData[indexOfMonth].1.append(["from": date, "to": date])
                    isDataSet = true
                    break
                }
            }
            if !isDataSet {
                eventsData.append((dateStructureToReorder, [["from": date, "to": date]]))
            }
        }

        var arrayToReturn = [[[String: Double]]]()
        for (_, events) in eventsData {
            arrayToReturn.append(events)
        }
        return arrayToReturn
    }

    private func getUTCDateStructureFor(_ date: TimeInterval) -> DateStructure {
        let anotherFormatter = DateFormatter()
        anotherFormatter.timeZone = TimeZone(abbreviation: "UTC")
        let nsDate = Date(timeIntervalSince1970: date)
        anotherFormatter.dateFormat = "yyyy"
        let year = Int(anotherFormatter.string(from: nsDate))!
        anotherFormatter.dateFormat = "MM"
        let month = Int(anotherFormatter.string(from: nsDate))!
        anotherFormatter.dateFormat = "dd"
        let day = Int(anotherFormatter.string(from: nsDate))!
        return DateStructure(day: day, month: month, year: year)
    }

    private func getNextDayTimestamp(_ date: Double) -> Double {
        return date + 86400000
    }

    private func getPreviousDayTimestamp(_ date: Double) -> Double {
        return date - 86400000
    }

    private func manageTimeZoneChange() {
        let yearOrderedArray = formattedEvents.sorted { $0.key < $1.key }
        for (year, monthsDictionary) in yearOrderedArray {
            let monthOrderedArray = monthsDictionary.sorted { $0.key < $1.key }
            for (month, daysDictionary) in monthOrderedArray {
                let dayOrderedArray = daysDictionary.sorted { $0.key < $1.key }
                for (day, event) in dayOrderedArray {
                    if let shouldCorrectForFirstDay = shouldCorrectTimeZoneForFirstDay() {
                        if shouldCorrectForFirstDay {
                            if day == 1 && (event == .StartUnavailable || event == .SingleDayUnavailable) {
                                formattedEvents[year]![month]![day] = nil
                                if event == .StartUnavailable {
                                    formattedEvents[year]![month]![day + 1] = .StartUnavailable
                                }
                                let presentDate = DateStructure(day: day, month: month, year: year)
                                let previousDate = presentDate.getPreviousDay()
                                insertEvent(year: previousDate.year, month: previousDate.month, day: previousDate.day, type: .SingleDayUnavailable)
                            }
                        } else {
                            if day == DateHelper.getMaxDays(year, month: month) && (event == .EndUnavailable || event == .SingleDayUnavailable) {
                                formattedEvents[year]![month]![day] = nil
                                if event == .EndUnavailable {
                                    formattedEvents[year]![month]![day - 1] = .EndUnavailable
                                }
                                let presentDate = DateStructure(day: day, month: month, year: year)
                                // FIX: was incorrectly calling getPreviousDay() — should be getNextDay()
                                let nextDate = presentDate.getNextDay()
                                insertEvent(year: nextDate.year, month: nextDate.month, day: nextDate.day, type: .SingleDayUnavailable)
                            }
                        }
                    }
                }
            }
        }
    }

    func shouldCorrectTimeZoneForFirstDay() -> Bool? {
        let offset = DateHelper.localTimeZoneOffset()
        if offset < 0 { return false }
        if offset > 0 { return true }
        return nil
    }

    func saveEvents() -> (removedUnavailability: [Date], addedUnavailability: [Date]) {
        var initialUnavailableDates = [Date]()

        for (year, monthsDictionary) in initialEvents {
            for (month, daysDictionary) in monthsDictionary {
                for (day, event) in daysDictionary {
                    if event == .StartUnavailable || event == .IntermediateUnavailable || event == .EndUnavailable || event == .SingleDayUnavailable {
                        initialUnavailableDates.append(DateStructure(day: day, month: month, year: year).getNSDate())
                    }
                }
            }
        }

        var finalUnavailableDates = [Date]()

        for (year, monthsDictionary) in formattedEvents {
            for (month, daysDictionary) in monthsDictionary {
                for (day, event) in daysDictionary {
                    if event == .StartUnavailable || event == .IntermediateUnavailable || event == .EndUnavailable || event == .SingleDayUnavailable {
                        finalUnavailableDates.append(DateStructure(day: day, month: month, year: year).getNSDate())
                    }
                }
            }
        }

        // FIX: Use Set-based deduplication instead of fragile index-based removal
        let initialSet = Set(initialUnavailableDates.map { $0.timeIntervalSince1970 })
        let finalSet = Set(finalUnavailableDates.map { $0.timeIntervalSince1970 })

        let removedDates = initialUnavailableDates.filter { !finalSet.contains($0.timeIntervalSince1970) }
        let addedDates = finalUnavailableDates.filter { !initialSet.contains($0.timeIntervalSince1970) }

        initialEvents = formattedEvents

        let removedShifted = removedDates.map { $0.getNextDay() }
        let addedShifted = addedDates.map { $0.getNextDay() }

        return (removedShifted, addedShifted)
    }
}
