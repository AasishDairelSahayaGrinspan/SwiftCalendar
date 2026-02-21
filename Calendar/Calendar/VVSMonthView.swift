//
//  VVSMonthView.swift
//  Calendar
//
//  Created by Vishal on 10/16/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import UIKit

protocol MonthsViewDelegate {
    func didUpdateEvents()
    func didSelectDate(_ date: Date)
}

class MonthView: UIView {

    var isEditable: Bool = false
    var delegate: MonthsViewDelegate!
    var defaultCalendarProperties: DefaultCalendarProperties!

    var dateStruct: DateStructure!
    var eventsModel: CalendarEventsModel!
    let buttonsView = UIView()
    var calendarType: CalendarType!
    var dateSelectionBackGroundView: UIView?
    var selectedDate: DateStructure?
    var customizableCalendar: CustomizableCalendar!

    init(frame: CGRect, dateStruct: DateStructure, eventsModel: CalendarEventsModel, delegate: MonthsViewDelegate, calendarType: CalendarType, selectedDate: DateStructure?, superView: CustomizableCalendar, isEditable: Bool, defaultCalendarProperties: DefaultCalendarProperties) {
        super.init(frame: frame)
        for subView in self.subviews {
            subView.removeFromSuperview()
        }
        self.dateStruct = dateStruct
        self.defaultCalendarProperties = defaultCalendarProperties
        self.eventsModel = eventsModel
        self.delegate = delegate
        self.calendarType = calendarType
        self.selectedDate = selectedDate
        self.customizableCalendar = superView
        self.isEditable = isEditable
        self.addSubview(createDateButtons(self.dateStruct))
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    func createDateButtons(_ date1: DateStructure) -> UIView {
        let baseView = UIView(frame: CGRect(x: 0, y: 0, width: self.frame.size.width, height: self.frame.size.height))
        baseView.backgroundColor = UIColor.clear
        baseView.tag = Int(String(date1.month) + String(date1.year)) ?? 0
        if calendarType == .simpleHorizontal || calendarType == .calendarFeed {
            createLabel(baseView)
        }
        let buttonsViewFrame: CGRect

        if calendarType == .elaborateVertical || calendarType == .simpleDateSelection {
            buttonsViewFrame = CGRect(x: 0, y: 0, width: self.frame.size.width, height: self.frame.size.height)
        } else {
            buttonsViewFrame = CGRect(x: 0, y: self.frame.size.height * (1.0 / 7.0), width: self.frame.size.width, height: self.frame.size.height * (6.0 / 7.0))
        }

        buttonsView.frame = buttonsViewFrame
        buttonsView.backgroundColor = UIColor.clear
        baseView.addSubview(buttonsView)
        let buttonHeight = buttonsView.frame.size.height / 6
        let buttonWidth = buttonsView.frame.size.width / 7

        var startDay = (DateHelper.getDayOfWeek(String(date1.year) + "-" + String(date1.month) + "-01") ?? 1) - 1
        var dateButtons = [UIButton]()
        var lines = [UIView]()
        var days = 0

        let maxDays = DateHelper.getMaxDays(date1.year, month: date1.month)

        for i in 0...5 {
            for j in 0...6 {
                if startDay <= 0 && days < maxDays {
                    dateButtons.append(UIButton(frame: CGRect(x: CGFloat(j) * buttonWidth, y: CGFloat(i) * buttonHeight, width: buttonWidth, height: buttonHeight)))

                    dateButtons[days].setTitle(String(days + 1), for: .normal)
                    dateButtons[days].titleLabel?.font = defaultCalendarProperties.dateFont
                    let now = DateStructure(day: days + 1, month: date1.month, year: date1.year)
                    if calendarType == .simpleDateSelection {
                        if now.getNSDate().timeIntervalSince1970 < DateHelper.getDate().getNSDate().timeIntervalSince1970 {
                            dateButtons[days].setTitleColor(defaultCalendarProperties.pastDateColor, for: .normal)
                            dateButtons[days].isUserInteractionEnabled = false
                        } else {
                            dateButtons[days].setTitleColor(defaultCalendarProperties.dateColor, for: .normal)
                            dateButtons[days].setTitleColor(defaultCalendarProperties.dateHighlightedColor, for: .highlighted)
                            dateButtons[days].isUserInteractionEnabled = true
                            dateButtons[days].tag = days + 1
                            dateButtons[days].addTarget(self, action: #selector(didSelectDate(_:)), for: .touchUpInside)
                        }
                    } else {
                        dateButtons[days].setTitleColor(defaultCalendarProperties.dateColor, for: .normal)
                        dateButtons[days].setTitleColor(defaultCalendarProperties.dateHighlightedColor, for: .highlighted)
                        if calendarType == .elaborateVertical {
                            if now.getNSDate().timeIntervalSince1970 < DateHelper.getDate().getNSDate().timeIntervalSince1970 {
                                dateButtons[days].setTitleColor(defaultCalendarProperties.pastDateColor, for: .normal)
                                dateButtons[days].isUserInteractionEnabled = false
                            } else {
                                dateButtons[days].isUserInteractionEnabled = isEditable
                            }
                        } else {
                            dateButtons[days].isUserInteractionEnabled = true
                        }
                        dateButtons[days].tag = days + 1
                        dateButtons[days].addTarget(self, action: #selector(didSelectDate(_:)), for: .touchUpInside)
                    }

                    if calendarType == .simpleDateSelection || calendarType == .elaborateVertical {
                        if days + 1 == 1 {
                            let monthLabel = UILabel(frame: CGRect(x: 0, y: -dateButtons[days].frame.size.height / 5, width: dateButtons[days].frame.size.width, height: dateButtons[days].frame.size.height / 3))
                            monthLabel.text = DateHelper.getMonthString(date1.month, stringType: .ThreeLetterAllButFirstLower)
                            monthLabel.textAlignment = .center
                            monthLabel.font = defaultCalendarProperties.dayOfWeekFont
                            monthLabel.backgroundColor = UIColor.clear
                            if now.year == DateHelper.getDate().year && now.month == DateHelper.getDate().month {
                                monthLabel.textColor = UIColor.green
                            } else {
                                monthLabel.textColor = UIColor.white
                            }
                            dateButtons[days].addSubview(monthLabel)
                        }
                    }

                    if calendarType != .simpleDateSelection {
                        if let eventType = eventsModel.formattedEvents[now.year]?[now.month]?[now.day] {
                            addEventHighlights(dateButtons[days], highlightType: eventType)
                        }

                        if now.year == DateHelper.getDate().year && now.month == DateHelper.getDate().month && now.day == DateHelper.getDate().day {
                            dateButtons[days].setTitleColor(defaultCalendarProperties.todayColor, for: .normal)

                            let todayHighlightShapeLayer = CAShapeLayer()
                            todayHighlightShapeLayer.frame = CGRect(
                                x: dateButtons[days].frame.size.width / 2 - dateButtons[days].frame.size.width * 0.070,
                                y: dateButtons[days].frame.size.height * 0.85,
                                width: dateButtons[days].frame.size.width * 0.15,
                                height: dateButtons[days].frame.size.width * 0.15
                            )
                            todayHighlightShapeLayer.zPosition = -1
                            dateButtons[days].layer.addSublayer(todayHighlightShapeLayer)
                            todayHighlightShapeLayer.fillColor = defaultCalendarProperties.todayColor.cgColor
                            todayHighlightShapeLayer.path = UIBezierPath(roundedRect: todayHighlightShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: todayHighlightShapeLayer.frame.size.height / 2, height: todayHighlightShapeLayer.frame.size.height / 2)).cgPath
                        }
                    }
                    buttonsView.addSubview(dateButtons[days])
                    if calendarType == .simpleDateSelection {
                        if let selectedDate = selectedDate, DateStructure.areEqual(selectedDate, date2: now) {
                            manageDateSelection(dateButtons[days].tag)
                        }
                    }
                    days += 1

                } else {
                    startDay -= 1
                }
            }
            if defaultCalendarProperties.needSeparator {
                lines.append(UIView(frame: CGRect(x: CGFloat(0), y: buttonHeight * CGFloat(i), width: buttonsView.frame.size.width, height: CGFloat(1))))
                lines[i].backgroundColor = defaultCalendarProperties.separatorColor
                buttonsView.addSubview(lines[i])
            }
        }

        return baseView
    }

    func addEventHighlights(_ viewToAddOn: UIView, highlightType: EventType) {
        if highlightType == .StartUnavailable {
            let circleShapeLayer = CAShapeLayer()
            circleShapeLayer.frame = CGRect(x: viewToAddOn.frame.size.width * ((1 - defaultCalendarProperties.eventFitScale) / 2), y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            circleShapeLayer.zPosition = -2
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath

            let rectangleShapeLayer = CAShapeLayer()
            rectangleShapeLayer.frame = CGRect(x: viewToAddOn.frame.size.width / 2, y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width / 2 + 2, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            rectangleShapeLayer.zPosition = -2
            rectangleShapeLayer.path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: rectangleShapeLayer.frame.size.width, height: rectangleShapeLayer.frame.size.height)).cgPath
            viewToAddOn.layer.addSublayer(rectangleShapeLayer)
            rectangleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            (viewToAddOn as? UIButton)?.setTitleColor(defaultCalendarProperties.continuousEventTextColor, for: .normal)
        } else if highlightType == .IntermediateUnavailable {
            let rectangleShapeLayer = CAShapeLayer()
            rectangleShapeLayer.frame = CGRect(x: 0, y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width + 1, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            rectangleShapeLayer.zPosition = -2
            rectangleShapeLayer.path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: rectangleShapeLayer.frame.size.width, height: rectangleShapeLayer.frame.size.height)).cgPath
            viewToAddOn.layer.addSublayer(rectangleShapeLayer)
            rectangleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            (viewToAddOn as? UIButton)?.setTitleColor(defaultCalendarProperties.continuousEventTextColor, for: .normal)
        } else if highlightType == .EndUnavailable {
            let circleShapeLayer = CAShapeLayer()
            circleShapeLayer.frame = CGRect(x: viewToAddOn.frame.size.width * ((1 - defaultCalendarProperties.eventFitScale) / 2), y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            circleShapeLayer.zPosition = -2
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath

            let rectangleShapeLayer = CAShapeLayer()
            rectangleShapeLayer.frame = CGRect(x: 0, y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width / 2 + 2, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            rectangleShapeLayer.zPosition = -2
            rectangleShapeLayer.path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: rectangleShapeLayer.frame.size.width, height: rectangleShapeLayer.frame.size.height)).cgPath
            viewToAddOn.layer.addSublayer(rectangleShapeLayer)
            rectangleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            (viewToAddOn as? UIButton)?.setTitleColor(defaultCalendarProperties.continuousEventTextColor, for: .normal)
        } else if highlightType == .SingleDayUnavailable {
            let circleShapeLayer = CAShapeLayer()
            circleShapeLayer.frame = CGRect(x: viewToAddOn.frame.size.width * ((1 - defaultCalendarProperties.eventFitScale) / 2), y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2), width: viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale, height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale)
            circleShapeLayer.zPosition = -2
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.fillColor = defaultCalendarProperties.continuousEventColor.cgColor
            circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath
            (viewToAddOn as? UIButton)?.setTitleColor(defaultCalendarProperties.continuousEventTextColor, for: .normal)
        }

        if highlightType == .UnconfirmedEvent {
            let circleShapeLayer = CAShapeLayer()
            let dimension = viewToAddOn.frame.size.height < viewToAddOn.frame.size.width ? viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2 : viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2
            circleShapeLayer.frame = CGRect(x: (viewToAddOn.frame.size.width - dimension) / 2, y: (viewToAddOn.frame.size.height - dimension) / 2, width: dimension, height: dimension)
            circleShapeLayer.zPosition = -1
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.path = UIBezierPath(roundedRect: CGRect(origin: CGPoint.zero, size: circleShapeLayer.frame.size), cornerRadius: circleShapeLayer.frame.width / 2).cgPath
            circleShapeLayer.lineDashPattern = [4, 3]
            circleShapeLayer.fillColor = UIColor.clear.cgColor
            circleShapeLayer.strokeColor = defaultCalendarProperties.eventColor.cgColor
            circleShapeLayer.lineWidth = defaultCalendarProperties.eventCircleWidth
        }
        if highlightType == .ConfirmedEvent {
            let circleShapeLayer = CAShapeLayer()
            let dimension = viewToAddOn.frame.size.height < viewToAddOn.frame.size.width ? viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2 : viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2
            circleShapeLayer.frame = CGRect(x: (viewToAddOn.frame.size.width - dimension) / 2, y: (viewToAddOn.frame.size.height - dimension) / 2, width: dimension, height: dimension)
            circleShapeLayer.zPosition = -1
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.fillColor = UIColor.clear.cgColor
            circleShapeLayer.strokeColor = defaultCalendarProperties.eventColor.cgColor
            circleShapeLayer.lineWidth = defaultCalendarProperties.eventCircleWidth
            circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath
        }
        if highlightType == .CancelledDay {
            let circleShapeLayer = CAShapeLayer()
            let dimension = viewToAddOn.frame.size.height < viewToAddOn.frame.size.width ? viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2 : viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale - defaultCalendarProperties.eventCircleWidth / 2
            circleShapeLayer.frame = CGRect(x: (viewToAddOn.frame.size.width - dimension) / 2, y: (viewToAddOn.frame.size.height - dimension) / 2, width: dimension, height: dimension)
            circleShapeLayer.zPosition = -1
            viewToAddOn.layer.addSublayer(circleShapeLayer)
            circleShapeLayer.fillColor = UIColor.clear.cgColor
            circleShapeLayer.strokeColor = defaultCalendarProperties.cancelledEventColor.cgColor
            circleShapeLayer.lineWidth = defaultCalendarProperties.eventCircleWidth
            circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath
        }
    }

    func createLabel(_ viewToAddOn: UIView) {
        let labelHeight = self.frame.size.height / 6.0
        let labelWidth = self.frame.size.width / 7.0
        var dayOfWeek = [UILabel]()
        var weekDays = [String]()
        if defaultCalendarProperties.dayFormat == .singleLetter {
            weekDays = defaultCalendarProperties.singleLetterDays
        } else {
            weekDays = defaultCalendarProperties.threeLetterDays
        }
        for i in 0...6 {
            dayOfWeek.append(UILabel(frame: CGRect(x: CGFloat(i) * labelWidth, y: CGFloat(0), width: labelWidth, height: labelHeight)))
            dayOfWeek[i].text = weekDays[i]
            dayOfWeek[i].textAlignment = .center
            dayOfWeek[i].font = defaultCalendarProperties.dayOfWeekFont
            dayOfWeek[i].textColor = defaultCalendarProperties.daysOfWeekColor
            dayOfWeek[i].backgroundColor = UIColor.clear
            viewToAddOn.addSubview(dayOfWeek[i])
        }
    }

    @objc func didSelectDate(_ sender: UIButton) {
        if calendarType == .simpleDateSelection {
            manageDateSelection(sender.tag)
            var dateTapped = self.dateStruct!
            dateTapped.day = sender.tag
            delegate?.didSelectDate(dateTapped.getNSDate())
        } else {
            var dateTapped = self.dateStruct!
            dateTapped.day = sender.tag
            delegate?.didSelectDate(dateTapped.getNSDate())
            if calendarType == .elaborateVertical {
                manageEvents(sender.tag)
            }
        }
    }

    private func manageDateSelection(_ buttonTag: Int) {
        guard let buttonTapped = buttonsView.viewWithTag(buttonTag) else { return }
        var dateTapped = self.dateStruct!
        dateTapped.day = buttonTag
        if dateSelectionBackGroundView == nil {
            dateSelectionBackGroundView = buttonTapped
            addSelectionShape(dateSelectionBackGroundView!)
        } else {
            removeSelectionShape(dateSelectionBackGroundView!)
            dateSelectionBackGroundView = buttonTapped
            addSelectionShape(dateSelectionBackGroundView!)
        }
        customizableCalendar.selectedDate = dateTapped
    }

    private func addSelectionShape(_ viewToAddOn: UIView) {
        let circleShapeLayer = CAShapeLayer()
        circleShapeLayer.frame = CGRect(
            x: viewToAddOn.frame.size.width * ((1 - defaultCalendarProperties.eventFitScale) / 2),
            y: viewToAddOn.frame.size.height * ((1 - defaultCalendarProperties.eventFitScale) / 2),
            width: viewToAddOn.frame.size.width * defaultCalendarProperties.eventFitScale,
            height: viewToAddOn.frame.size.height * defaultCalendarProperties.eventFitScale
        )
        circleShapeLayer.zPosition = -2
        viewToAddOn.layer.addSublayer(circleShapeLayer)
        circleShapeLayer.fillColor = UIColor.green.cgColor
        circleShapeLayer.path = UIBezierPath(roundedRect: circleShapeLayer.bounds, byRoundingCorners: .allCorners, cornerRadii: CGSize(width: circleShapeLayer.frame.size.height / 2, height: circleShapeLayer.frame.size.height / 2)).cgPath
        (viewToAddOn as? UIButton)?.setTitleColor(defaultCalendarProperties.selectedDateColor, for: .normal)
    }

    private func removeSelectionShape(_ fromView: UIView) {
        if let drawingLayers = fromView.layer.sublayers {
            for layer in drawingLayers {
                if layer is CAShapeLayer {
                    layer.removeFromSuperlayer()
                }
            }
        }
        (fromView as? UIButton)?.setTitleColor(defaultCalendarProperties.dateColor, for: .normal)
    }

    // MARK: - Helper to remove shape layers from a view

    private func removeShapeLayers(from view: UIView) {
        if let drawingLayers = view.layer.sublayers {
            for layer in drawingLayers where layer is CAShapeLayer {
                layer.removeFromSuperlayer()
            }
        }
    }

    func manageEvents(_ buttonTag: Int) {
        guard let buttonTapped = buttonsView.viewWithTag(buttonTag) else { return }
        var dateTapped = self.dateStruct!
        dateTapped.day = buttonTag
        if let tappedEventType = eventsModel.getEventTypeForDate(dateTapped) {
            if tappedEventType == .EndUnavailable {
                removeShapeLayers(from: buttonTapped)
                let previousDay = dateTapped.getPreviousDay()
                eventsModel.formattedEvents[dateTapped.year]?[dateTapped.month]?[dateTapped.day] = nil

                let previousDayEventType = eventsModel.getEventTypeForDate(previousDay)
                if let day = eventsModel.formattedEvents[previousDay.year]?[previousDay.month] {
                    if day[previousDay.day] == .StartUnavailable {
                        eventsModel.formattedEvents[previousDay.year]![previousDay.month]![previousDay.day] = .SingleDayUnavailable
                    } else if day[previousDay.day] == .IntermediateUnavailable {
                        eventsModel.formattedEvents[previousDay.year]![previousDay.month]![previousDay.day] = .EndUnavailable
                    }
                }

                if dateTapped.month == previousDay.month {
                    if let previousButton = buttonsView.viewWithTag(previousDay.day) {
                        removeShapeLayers(from: previousButton)
                        if previousDayEventType == .StartUnavailable {
                            addEventHighlights(previousButton, highlightType: .SingleDayUnavailable)
                        } else if previousDayEventType == .IntermediateUnavailable {
                            addEventHighlights(previousButton, highlightType: .EndUnavailable)
                        }
                    }
                } else {
                    delegate?.didUpdateEvents()
                }
            } else if tappedEventType == .IntermediateUnavailable {
                removeShapeLayers(from: buttonTapped)
                let nextDay = dateTapped.getNextDay()
                let previousDay = dateTapped.getPreviousDay()
                eventsModel.formattedEvents[dateTapped.year]?[dateTapped.month]?[dateTapped.day] = nil

                let previousDayEventType = eventsModel.getEventTypeForDate(previousDay)
                if let day = eventsModel.formattedEvents[previousDay.year]?[previousDay.month] {
                    if day[previousDay.day] == .StartUnavailable {
                        eventsModel.formattedEvents[previousDay.year]![previousDay.month]![previousDay.day] = .SingleDayUnavailable
                    } else if day[previousDay.day] == .IntermediateUnavailable {
                        eventsModel.formattedEvents[previousDay.year]![previousDay.month]![previousDay.day] = .EndUnavailable
                    }
                }

                let nextDayEventType = eventsModel.getEventTypeForDate(nextDay)
                if let day = eventsModel.formattedEvents[nextDay.year]?[nextDay.month] {
                    if day[nextDay.day] == .EndUnavailable {
                        eventsModel.formattedEvents[nextDay.year]![nextDay.month]![nextDay.day] = .SingleDayUnavailable
                    } else if day[nextDay.day] == .IntermediateUnavailable {
                        eventsModel.formattedEvents[nextDay.year]![nextDay.month]![nextDay.day] = .StartUnavailable
                    }
                }

                if dateTapped.month == nextDay.month, let nextButton = buttonsView.viewWithTag(nextDay.day) {
                    removeShapeLayers(from: nextButton)
                    if nextDayEventType == .EndUnavailable { addEventHighlights(nextButton, highlightType: .SingleDayUnavailable) }
                    else if nextDayEventType == .IntermediateUnavailable { addEventHighlights(nextButton, highlightType: .StartUnavailable) }
                } else { delegate?.didUpdateEvents() }

                if dateTapped.month == previousDay.month, let previousButton = buttonsView.viewWithTag(previousDay.day) {
                    removeShapeLayers(from: previousButton)
                    if previousDayEventType == .StartUnavailable { addEventHighlights(previousButton, highlightType: .SingleDayUnavailable) }
                    else if previousDayEventType == .IntermediateUnavailable { addEventHighlights(previousButton, highlightType: .EndUnavailable) }
                } else { delegate?.didUpdateEvents() }

            } else if tappedEventType == .StartUnavailable {
                removeShapeLayers(from: buttonTapped)
                let nextDay = dateTapped.getNextDay()
                eventsModel.formattedEvents[dateTapped.year]?[dateTapped.month]?[dateTapped.day] = nil

                let nextDayEventType = eventsModel.getEventTypeForDate(nextDay)
                if let day = eventsModel.formattedEvents[nextDay.year]?[nextDay.month] {
                    if day[nextDay.day] == .EndUnavailable {
                        eventsModel.formattedEvents[nextDay.year]![nextDay.month]![nextDay.day] = .SingleDayUnavailable
                    } else if day[nextDay.day] == .IntermediateUnavailable {
                        eventsModel.formattedEvents[nextDay.year]![nextDay.month]![nextDay.day] = .StartUnavailable
                    }
                }

                if dateTapped.month == nextDay.month, let nextButton = buttonsView.viewWithTag(nextDay.day) {
                    removeShapeLayers(from: nextButton)
                    if nextDayEventType == .EndUnavailable { addEventHighlights(nextButton, highlightType: .SingleDayUnavailable) }
                    else if nextDayEventType == .IntermediateUnavailable { addEventHighlights(nextButton, highlightType: .StartUnavailable) }
                } else { delegate?.didUpdateEvents() }

            } else if tappedEventType == .SingleDayUnavailable {
                removeShapeLayers(from: buttonTapped)
                eventsModel.formattedEvents[dateTapped.year]?[dateTapped.month]?[dateTapped.day] = nil
            }
        } else {
            handleNewUnavailableTap(dateTapped: dateTapped, buttonTapped: buttonTapped)
        }
    }

    // MARK: - Handle adding new unavailable event

    private func handleNewUnavailableTap(dateTapped: DateStructure, buttonTapped: UIView) {
        let nextDay = dateTapped.getNextDay()
        let previousDay = dateTapped.getPreviousDay()
        let nextDayEvent = eventsModel.getEventTypeForDate(nextDay)
        let previousDayEvent = eventsModel.getEventTypeForDate(previousDay)
        let weekDay = DateHelper.getDayOfWeek(dateTapped.getNSDate())
        let lastDay = DateHelper.getMaxDays(dateTapped.year, month: dateTapped.month)

        if isNoBlockingEvent(nextDayEvent) && isNoBlockingEvent(previousDayEvent) {
            addEventHighlights(buttonTapped, highlightType: .SingleDayUnavailable)
            updateModel(dateTapped, eventType: .SingleDayUnavailable)
        } else if weekDay == 1 || dateTapped.day == 1 {
            handleLeftEdgeTap(dateTapped: dateTapped, buttonTapped: buttonTapped, nextDay: nextDay, nextDayEvent: nextDayEvent)
        } else if weekDay == 7 || dateTapped.day == lastDay {
            handleRightEdgeTap(dateTapped: dateTapped, buttonTapped: buttonTapped, previousDay: previousDay, previousDayEvent: previousDayEvent)
        } else {
            handleMiddleTap(dateTapped: dateTapped, buttonTapped: buttonTapped, nextDay: nextDay, previousDay: previousDay, nextDayEvent: nextDayEvent, previousDayEvent: previousDayEvent)
        }
    }

    private func isNoBlockingEvent(_ event: EventType?) -> Bool {
        return event == nil || event == .ConfirmedEvent || event == .UnconfirmedEvent
    }

    private func handleLeftEdgeTap(dateTapped: DateStructure, buttonTapped: UIView, nextDay: DateStructure, nextDayEvent: EventType?) {
        if isNoBlockingEvent(nextDayEvent) {
            addEventHighlights(buttonTapped, highlightType: .SingleDayUnavailable)
            updateModel(dateTapped, eventType: .SingleDayUnavailable)
        } else if nextDayEvent == .StartUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .StartUnavailable)
            updateModel(nextDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if nextDayEvent == .SingleDayUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .StartUnavailable)
            updateModel(nextDay, eventType: .EndUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .EndUnavailable)
        }
    }

    private func handleRightEdgeTap(dateTapped: DateStructure, buttonTapped: UIView, previousDay: DateStructure, previousDayEvent: EventType?) {
        if isNoBlockingEvent(previousDayEvent) {
            addEventHighlights(buttonTapped, highlightType: .SingleDayUnavailable)
            updateModel(dateTapped, eventType: .SingleDayUnavailable)
        } else if previousDayEvent == .EndUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .EndUnavailable)
            updateModel(previousDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if previousDayEvent == .SingleDayUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .EndUnavailable)
            updateModel(previousDay, eventType: .StartUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .StartUnavailable)
        }
    }

    private func handleMiddleTap(dateTapped: DateStructure, buttonTapped: UIView, nextDay: DateStructure, previousDay: DateStructure, nextDayEvent: EventType?, previousDayEvent: EventType?) {
        if nextDayEvent == .StartUnavailable && previousDayEvent == .EndUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateModel(nextDay, eventType: .IntermediateUnavailable)
            updateModel(previousDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if isNoBlockingEvent(nextDayEvent) && previousDayEvent == .EndUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .EndUnavailable)
            updateModel(previousDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if nextDayEvent == .StartUnavailable && isNoBlockingEvent(previousDayEvent) {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .StartUnavailable)
            updateModel(nextDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if nextDayEvent == .SingleDayUnavailable && previousDayEvent == .SingleDayUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateModel(nextDay, eventType: .EndUnavailable)
            updateModel(previousDay, eventType: .StartUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .EndUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .StartUnavailable)
        } else if isNoBlockingEvent(nextDayEvent) && previousDayEvent == .SingleDayUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .EndUnavailable)
            updateModel(previousDay, eventType: .StartUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .StartUnavailable)
        } else if nextDayEvent == .SingleDayUnavailable && isNoBlockingEvent(previousDayEvent) {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .StartUnavailable)
            updateModel(nextDay, eventType: .EndUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .EndUnavailable)
        } else if nextDayEvent == .SingleDayUnavailable && previousDayEvent == .EndUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateModel(nextDay, eventType: .EndUnavailable)
            updateModel(previousDay, eventType: .IntermediateUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .EndUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
        } else if nextDayEvent == .StartUnavailable && previousDayEvent == .SingleDayUnavailable {
            addAndUpdate(buttonTapped, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateModel(nextDay, eventType: .IntermediateUnavailable)
            updateModel(previousDay, eventType: .StartUnavailable)
            updateNeighborButton(nextDay, dateTapped: dateTapped, type: .IntermediateUnavailable)
            updateNeighborButton(previousDay, dateTapped: dateTapped, type: .StartUnavailable)
        }
    }

    // MARK: - DRY helpers

    private func addAndUpdate(_ view: UIView, dateTapped: DateStructure, type: EventType) {
        addEventHighlights(view, highlightType: type)
        updateModel(dateTapped, eventType: type)
    }

    private func updateNeighborButton(_ neighbor: DateStructure, dateTapped: DateStructure, type: EventType) {
        if neighbor.month == dateTapped.month {
            if let button = buttonsView.viewWithTag(neighbor.day) {
                removeShapeLayers(from: button)
                addEventHighlights(button, highlightType: type)
            }
        } else {
            delegate?.didUpdateEvents()
        }
    }

    func updateModel(_ dateStructure: DateStructure, eventType: EventType) {
        if eventsModel.formattedEvents[dateStructure.year] != nil {
            if eventsModel.formattedEvents[dateStructure.year]![dateStructure.month] != nil {
                eventsModel.formattedEvents[dateStructure.year]![dateStructure.month]![dateStructure.day] = eventType
            } else {
                eventsModel.formattedEvents[dateStructure.year]![dateStructure.month] = [dateStructure.day: eventType]
            }
        } else {
            eventsModel.formattedEvents[dateStructure.year] = [dateStructure.month: [dateStructure.day: eventType]]
        }
    }
}
