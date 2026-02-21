//
//  CalendarTest.swift
//  Calendar
//
//  Created by Vishal on 9/10/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import UIKit

class CalendarTest: UIViewController, CustomizableCalendarDelegate, CustomizableCalendarDataSource {

    var customCalendarView: CustomizableCalendar!
    let monthAndYear = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(red: 23.0/255.0, green: 23.0/255.0, blue: 23.0/255.0, alpha: 1)

        customCalendarView = CustomizableCalendar(frame: CGRect(x: 0, y: 80, width: self.view.frame.size.width, height: self.view.frame.size.width), calendarType: .elaborateVertical)
        customCalendarView.delegate = self
        customCalendarView.dataSource = self
        customCalendarView.defaultCalendarProperties.dateFont = UIFont.systemFont(ofSize: 13)
        customCalendarView.defaultCalendarProperties.dayOfWeekFont = UIFont.systemFont(ofSize: 8)
        customCalendarView.isEditable = true
        self.view.addSubview(customCalendarView)

        monthAndYear.frame = CGRect(x: self.view.frame.size.width / 2 - 100, y: 40, width: 200, height: 20)
        monthAndYear.textAlignment = .center
        monthAndYear.textColor = UIColor.white
        self.view.addSubview(monthAndYear)
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }

    // MARK: - CustomizableCalendarDelegate

    func calendar(_ calendar: CustomizableCalendar, didSelectDay: Date, formattedDateString: String) {
        print(formattedDateString)
    }

    func calendar(_ calendar: CustomizableCalendar, monthChange: MonthYearStructure) {
        print("Month changed from \(monthChange.fromMonthName) \(monthChange.fromYear) to \(monthChange.toMonthName) \(monthChange.toYear)")
        monthAndYear.text = "\(monthChange.toMonthName) \(monthChange.toYear)"
    }

    // MARK: - CustomizableCalendarDataSource

    func eventDetails(_ calendar: CustomizableCalendar) -> [EventHighlightStruct] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        var eventsArray = [EventHighlightStruct]()
        if let date1 = formatter.date(from: "2016-01-12") {
            eventsArray.append(EventHighlightStruct(eventDate: date1, highlightType: .ConfirmedEvent))
        }
        if let date2 = formatter.date(from: "2016-01-20") {
            eventsArray.append(EventHighlightStruct(eventDate: date2, highlightType: .UnconfirmedEvent))
        }
        return eventsArray
    }

    func dateFormatRequired(_ calendar: CustomizableCalendar) -> String {
        return "yyyy-MM-dd"
    }

    func continuousEvent(_ calendar: CustomizableCalendar) -> [ContinuousEventStruct] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        var continuousEventsArray = [ContinuousEventStruct]()
        if let start = formatter.date(from: "2016-01-15"), let end = formatter.date(from: "2016-01-17") {
            continuousEventsArray.append(ContinuousEventStruct(startDate: start, endDate: end))
        }
        if let start = formatter.date(from: "2016-01-25"), let end = formatter.date(from: "2016-02-03") {
            continuousEventsArray.append(ContinuousEventStruct(startDate: start, endDate: end))
        }
        return continuousEventsArray
    }
}
