//
//  VVSCustomizableCalendar.swift
//  Calendar
//
//  Created by Vishal on 9/10/15.
//  Copyright © 2015 Y Media Labs. All rights reserved.
//

import UIKit

protocol CustomizableCalendarDelegate {
    func calendar(_ calendar: CustomizableCalendar, monthChange: MonthYearStructure)
    func calendar(_ calendar: CustomizableCalendar, didSelectDay: Date, formattedDateString: String)
}

protocol CustomizableCalendarDataSource {
    func eventDetails(_ calendar: CustomizableCalendar) -> [EventHighlightStruct]
    func dateFormatRequired(_ calendar: CustomizableCalendar) -> String
    func continuousEvent(_ calendar: CustomizableCalendar) -> [ContinuousEventStruct]
}

struct DefaultCalendarProperties {

    let presentYearSectionIndex = 10

    var calendarBackgroundColor = UIColor(red: 23.0/255.0, green: 23.0/255.0, blue: 23.0/255.0, alpha: 1)
    var dateColor = UIColor.white
    var dateHighlightedColor = UIColor.gray
    var todayColor = UIColor(red: 25.0/255.0, green: 214.0/255.0, blue: 189.0/255.0, alpha: 1.0)
    var todayHighlightedColor = UIColor(red: 25.0/255.0, green: 214.0/255.0, blue: 189.0/255.0, alpha: 1.0)
    var separatorColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.5)
    var daysOfWeekColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1)
    var continuousEventColor = UIColor(red: 96.0/255.0, green: 96.0/255.0, blue: 96.0/255.0, alpha: 1)
    var continuousEventTextColor = UIColor(red: 25.0/255.0, green: 24.0/255.0, blue: 25.0/255.0, alpha: 1.0)
    var eventColor = UIColor(red: 10.0/100.0, green: 84.0/100.0, blue: 74.0/100.0, alpha: 1.0)
    var cancelledEventColor = UIColor(red: 255.0/255.0, green: 59.0/255.0, blue: 95.0/255.0, alpha: 1.0)
    var pastDateColor = UIColor(red: 109.0/255.0, green: 109.0/255.0, blue: 109.0/255.0, alpha: 1.0)
    var selectedDateColor = UIColor(red: 25.0/100.0, green: 24.0/100.0, blue: 25.0/100.0, alpha: 1.0)

    var eventCircleWidth: CGFloat = 1
    var eventFitScale: CGFloat = 0.6
    var selectedDate: DateStructure?

    var dateFont: UIFont? = defaultFontForCalendar
    var dayOfWeekFont: UIFont? = defaultFontForCalendar
    var dayFormat: DaysOfWeekFormat = .singleLetter
    var needSeparator = false

    let threeLetterDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    let singleLetterDays = ["S", "M", "T", "W", "T", "F", "S"]
}

class CustomizableCalendar: UIView {

    let eventsModel = CalendarEventsModel()

    var defaultCalendarProperties = DefaultCalendarProperties()
    var dateFormat = String()

    var delegate: CustomizableCalendarDelegate?
    var dataSource: CustomizableCalendarDataSource?

    var cellItemSize = CGSize()

    var date = DateStructure(day: 0, month: 0, year: 0)

    var calendarFrame = defaultFrameForCalendar
    var fullFrame: CGRect!

    let calendarMonthCellIdentifier = "CalendarMonthCell"

    var calendarCollectionView: UICollectionView!
    var calendarDirection: UICollectionView.ScrollDirection = .vertical
    var previousPoint: CGPoint!

    var selectedDate: DateStructure?
    var calendarType: CalendarType!
    var isEditable = false
    var lastMonth: DateStructure?
    var lastIndexPath: IndexPath!

    private var isSetUp = false

    var centerPoint: CGPoint {
        return CGPoint(x: calendarCollectionView.frame.width / 2, y: calendarCollectionView.frame.height / 2)
    }

    // MARK: - Initializers

    init(frame: CGRect, calendarType: CalendarType) {
        super.init(frame: frame)
        let layout = UICollectionViewFlowLayout()

        self.calendarType = calendarType
        var calendarCollectionViewFrame = CGRect()
        if calendarType == .elaborateVertical {
            layout.sectionInset = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
            fullFrame = frame
            calendarFrame = CGRect(x: 0, y: 0, width: fullFrame.width, height: fullFrame.width * 6.0 / 7.0)
            calendarDirection = .vertical
            cellItemSize = CGSize(width: fullFrame.width, height: fullFrame.width * 6.0 / 7.0)
            layout.itemSize = cellItemSize
            layout.minimumInteritemSpacing = 20.0
            layout.minimumLineSpacing = 20.0
            calendarCollectionViewFrame = CGRect(x: 0, y: self.frame.size.height / 13.0, width: fullFrame.width, height: fullFrame.height - self.frame.size.height / 13.0)
        } else if calendarType == .simpleHorizontal {
            fullFrame = frame
            calendarFrame = frame
            calendarDirection = .horizontal
            cellItemSize = calendarFrame.size
            layout.itemSize = cellItemSize
            layout.minimumInteritemSpacing = 0
            layout.minimumLineSpacing = 0
            calendarCollectionViewFrame = CGRect(x: 0, y: 0, width: fullFrame.width, height: fullFrame.height)
        } else if calendarType == .calendarFeed {
            fullFrame = frame
            calendarFrame = frame
            calendarDirection = .horizontal
            cellItemSize = calendarFrame.size
            layout.itemSize = cellItemSize
            layout.minimumInteritemSpacing = 0
            layout.minimumLineSpacing = 0
            calendarCollectionViewFrame = CGRect(x: 0, y: 0, width: fullFrame.width, height: fullFrame.height)
        } else if calendarType == .simpleDateSelection {
            layout.sectionInset = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
            fullFrame = frame
            calendarFrame = CGRect(x: 0, y: 0, width: fullFrame.width, height: frame.height)
            calendarDirection = .vertical
            cellItemSize = CGSize(width: fullFrame.width, height: fullFrame.width * 6.0 / 7.0)
            layout.itemSize = cellItemSize
            layout.minimumInteritemSpacing = 20.0
            layout.minimumLineSpacing = 20.0
            calendarCollectionViewFrame = CGRect(x: 0, y: self.frame.size.height / 13.0, width: fullFrame.width, height: fullFrame.height - self.frame.size.height / 13.0)
        }
        layout.scrollDirection = calendarDirection
        calendarCollectionView = UICollectionView(frame: calendarCollectionViewFrame, collectionViewLayout: layout)
        calendarCollectionView.showsHorizontalScrollIndicator = false
        calendarCollectionView.showsVerticalScrollIndicator = false
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    // MARK: - Set Up

    func setEditableStateTo(_ state: Bool) {
        isEditable = state
        self.calendarCollectionView.reloadData()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // FIX: Guard against repeated setup on every layout pass
        guard !isSetUp else { return }
        isSetUp = true

        if calendarType == .elaborateVertical || calendarType == .simpleDateSelection {
            if calendarCollectionView.layer.mask == nil {
                let maskLayer = CAGradientLayer()
                maskLayer.locations = [NSNumber(value: 0.0), NSNumber(value: 0.2), NSNumber(value: 0.8), NSNumber(value: 1.0)]
                maskLayer.bounds = CGRect(x: 0, y: 0, width: calendarCollectionView.frame.size.width, height: calendarCollectionView.frame.size.height)
                maskLayer.anchorPoint = CGPoint.zero
                calendarCollectionView.layer.mask = maskLayer
            }
            scrollViewDidScroll(calendarCollectionView)
        }

        if let dataSource = self.dataSource {
            dateFormat = dataSource.dateFormatRequired(self)
            eventsModel.formatEvents(dataSource.eventDetails(self), continuousEvents: dataSource.continuousEvent(self))
        }

        if let delegate = self.delegate {
            let currentDate = DateHelper.getDate()
            let changesMade = MonthYearStructure(fromMonth: currentDate.month, fromMonthName: monthDictionary[currentDate.month]!, fromYear: currentDate.year, toMonth: currentDate.month, toMonthName: monthDictionary[currentDate.month]!, toYear: currentDate.year)
            delegate.calendar(self, monthChange: changesMade)
        }
        setUpCollectionView()
    }

    func setUpCollectionView() {
        calendarCollectionView.dataSource = self
        calendarCollectionView.delegate = self
        calendarCollectionView.backgroundColor = UIColor.clear
        let date = DateHelper.getDate()
        calendarCollectionView.isPagingEnabled = false
        if calendarDirection == .horizontal {
            let indexpath = calendarType == .calendarFeed ? IndexPath(item: 0, section: 0) : IndexPath(item: date.month - 1, section: defaultCalendarProperties.presentYearSectionIndex)
            calendarCollectionView.scrollToItem(at: indexpath, at: .centeredHorizontally, animated: false)
            lastIndexPath = indexpath
            previousPoint = CGPoint(x: calendarFrame.size.width * 2, y: 0.0)
        } else {
            let indexpath = calendarType == .calendarFeed ? IndexPath(item: 0, section: 0) : IndexPath(item: date.month - 1, section: defaultCalendarProperties.presentYearSectionIndex)
            calendarCollectionView.scrollToItem(at: indexpath, at: .centeredVertically, animated: false)
            lastIndexPath = indexpath
            previousPoint = CGPoint(x: 0.0, y: calendarFrame.size.height * 2)
        }
        if calendarType == .simpleHorizontal || calendarType == .calendarFeed {
            calendarCollectionView.isPagingEnabled = true
        }
        self.backgroundColor = defaultCalendarProperties.calendarBackgroundColor
        calendarCollectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: calendarMonthCellIdentifier)

        for subView in self.subviews {
            subView.removeFromSuperview()
        }
        self.addSubview(calendarCollectionView)
        if calendarType == .elaborateVertical || calendarType == .simpleDateSelection {
            createLabel(self)
        }
    }

    func createLabel(_ viewToAddOn: UIView) {
        let labelHeight = self.frame.size.height / 13.0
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
            dayOfWeek[i].textColor = UIColor.white
            dayOfWeek[i].backgroundColor = UIColor.clear
            viewToAddOn.addSubview(dayOfWeek[i])
            viewToAddOn.bringSubviewToFront(dayOfWeek[i])
        }
    }

    private func provideMonths(_ indexPath: IndexPath) -> DateStructure {
        if calendarType == .calendarFeed {
            return DateStructure(day: 1, month: indexPath.item + 1, year: DateHelper.getDate().year + indexPath.section)
        }

        if indexPath.section == defaultCalendarProperties.presentYearSectionIndex {
            return DateStructure(day: 1, month: indexPath.item + 1, year: DateHelper.getDate().year)
        } else if indexPath.section < defaultCalendarProperties.presentYearSectionIndex {
            return DateStructure(day: 1, month: indexPath.item + 1, year: DateHelper.getDate().year - (10 - indexPath.section))
        } else {
            return DateStructure(day: 1, month: indexPath.item + 1, year: DateHelper.getDate().year + (indexPath.section - 10))
        }
    }

    private func getNumberOfSections() -> Int {
        return calendarType == .calendarFeed ? 11 : (defaultCalendarProperties.presentYearSectionIndex * 2) + 1
    }
}

// MARK: - UICollectionView DataSource & Delegate

extension CustomizableCalendar: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return getNumberOfSections()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let monthCell = calendarCollectionView.dequeueReusableCell(withReuseIdentifier: calendarMonthCellIdentifier, for: indexPath)
        monthCell.backgroundColor = UIColor.clear

        let monthView = MonthView(
            frame: CGRect(x: 0, y: 0, width: cellItemSize.width, height: cellItemSize.height),
            dateStruct: provideMonths(indexPath),
            eventsModel: self.eventsModel,
            delegate: self,
            calendarType: self.calendarType,
            selectedDate: self.selectedDate,
            superView: self,
            isEditable: self.isEditable,
            defaultCalendarProperties: self.defaultCalendarProperties
        )
        for sVs in monthCell.subviews {
            sVs.removeFromSuperview()
        }
        monthCell.addSubview(monthView)
        return monthCell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print("Tapped")
    }
}

// MARK: - MonthsViewDelegate

extension CustomizableCalendar: MonthsViewDelegate {

    func didUpdateEvents() {
        calendarCollectionView.reloadData()
    }

    func didSelectDate(_ date: Date) {
        if let delegate = delegate {
            let formatter = DateFormatter()
            formatter.dateFormat = self.dateFormat
            delegate.calendar(self, didSelectDay: date, formattedDateString: formatter.string(from: date))
        }
        calendarCollectionView.reloadData()
    }
}

// MARK: - UIScrollViewDelegate

extension CustomizableCalendar: UIScrollViewDelegate {

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if calendarType == .simpleHorizontal || calendarType == .calendarFeed {
            if let delegate = self.delegate {
                let presentCenterPoint = calendarCollectionView.contentOffset.addPoint(centerPoint)
                let indexPath = calendarCollectionView.indexPathForItem(at: presentCenterPoint)
                lastIndexPath = indexPath
                if let indexPath = indexPath {
                    let presentDate = provideMonths(indexPath)
                    let lastDateStructure = lastMonth ?? presentDate
                    let changesMade = MonthYearStructure(fromMonth: lastDateStructure.month, fromMonthName: monthDictionary[lastDateStructure.month]!, fromYear: lastDateStructure.year, toMonth: presentDate.month, toMonthName: monthDictionary[presentDate.month]!, toYear: presentDate.year)
                    delegate.calendar(self, monthChange: changesMade)
                    lastMonth = presentDate
                }
            }
        }
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if calendarType == .elaborateVertical || calendarType == .simpleDateSelection {
            if scrollView.layer.mask != nil {
                let outerColor = UIColor(white: 1.0, alpha: 0.0).cgColor
                let innerColor = UIColor(white: 1.0, alpha: 1.0).cgColor
                let colors: [Any]

                if scrollView.contentOffset.y + scrollView.contentInset.top <= 0 {
                    colors = [innerColor, innerColor, innerColor, outerColor]
                } else if scrollView.contentOffset.y + scrollView.frame.size.height >= scrollView.contentSize.height {
                    colors = [outerColor, innerColor, innerColor, innerColor]
                } else {
                    colors = [outerColor, innerColor, innerColor, outerColor]
                }

                let gradientLayer = scrollView.layer.mask as! CAGradientLayer
                gradientLayer.colors = colors

                CATransaction.begin()
                CATransaction.setDisableActions(true)
                scrollView.layer.mask!.position = CGPoint(x: 0, y: scrollView.contentOffset.y)
                CATransaction.commit()
            }
        }
    }
}

// MARK: - Navigation Actions

extension CustomizableCalendar {

    func todayButton(_ sender: Any) {
        let date = DateHelper.getDate()
        let indexPath = calendarType == .calendarFeed ? IndexPath(item: 0, section: 0) : IndexPath(item: date.month - 1, section: defaultCalendarProperties.presentYearSectionIndex)
        lastIndexPath = indexPath
        calendarCollectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        if let delegate = self.delegate {
            let presentDate = provideMonths(indexPath)
            let lastDateStructure = lastMonth ?? presentDate
            let changesMade = MonthYearStructure(fromMonth: lastDateStructure.month, fromMonthName: monthDictionary[lastDateStructure.month]!, fromYear: lastDateStructure.year, toMonth: presentDate.month, toMonthName: monthDictionary[presentDate.month]!, toYear: presentDate.year)
            delegate.calendar(self, monthChange: changesMade)
            lastMonth = presentDate
        }
    }

    func forwardMonthAction(_ sender: Any) {
        let indexPathToMoveTo = getNextIndexPath(lastIndexPath)
        lastIndexPath = indexPathToMoveTo
        calendarCollectionView.scrollToItem(at: indexPathToMoveTo, at: .centeredHorizontally, animated: true)
        if let delegate = self.delegate {
            let presentDate = provideMonths(indexPathToMoveTo)
            let lastDateStructure = lastMonth ?? presentDate
            let changesMade = MonthYearStructure(fromMonth: lastDateStructure.month, fromMonthName: monthDictionary[lastDateStructure.month]!, fromYear: lastDateStructure.year, toMonth: presentDate.month, toMonthName: monthDictionary[presentDate.month]!, toYear: presentDate.year)
            delegate.calendar(self, monthChange: changesMade)
            lastMonth = presentDate
        }
    }

    func reverseMonthAction(_ sender: Any) {
        let indexPathToMoveTo = getPreviousIndexPath(lastIndexPath)
        lastIndexPath = indexPathToMoveTo
        calendarCollectionView.scrollToItem(at: indexPathToMoveTo, at: .centeredHorizontally, animated: true)
        if let delegate = self.delegate {
            let presentDate = provideMonths(indexPathToMoveTo)
            let lastDateStructure = lastMonth ?? presentDate
            let changesMade = MonthYearStructure(fromMonth: lastDateStructure.month, fromMonthName: monthDictionary[lastDateStructure.month]!, fromYear: lastDateStructure.year, toMonth: presentDate.month, toMonthName: monthDictionary[presentDate.month]!, toYear: presentDate.year)
            delegate.calendar(self, monthChange: changesMade)
            lastMonth = presentDate
        }
    }

    func getNextIndexPath(_ indexPath: IndexPath) -> IndexPath {
        let lastSectionIndex = calendarType == .calendarFeed ? 10 : (defaultCalendarProperties.presentYearSectionIndex * 2)
        let lastItemIndex = 11

        if indexPath.item + 1 > lastItemIndex {
            if indexPath.section + 1 <= lastSectionIndex {
                return IndexPath(item: 0, section: indexPath.section + 1)
            }
        } else {
            return IndexPath(item: indexPath.item + 1, section: indexPath.section)
        }
        return indexPath
    }

    func getPreviousIndexPath(_ indexPath: IndexPath) -> IndexPath {
        let firstSectionIndex = 0
        let firstItemIndex = 0
        let lastItemIndex = 11

        if indexPath.item - 1 < firstItemIndex {
            if indexPath.section - 1 >= firstSectionIndex {
                return IndexPath(item: lastItemIndex, section: indexPath.section - 1)
            }
        } else {
            return IndexPath(item: indexPath.item - 1, section: indexPath.section)
        }
        return indexPath
    }

    func savePresentState(_ sender: Any) -> (removedUnavailability: [Date], addedUnavailability: [Date]) {
        return eventsModel.saveEvents()
    }

    func getPresentState(_ sender: Any) -> [[[String: Double]]] {
        return eventsModel.saveAllEvents()
    }
}
