//
//  CalendarViewController.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 18/03/26.
//
import UIKit

final class CalendarViewController: UIViewController {

    let calendarView = UICalendarView()
    var onDateSelected: ((Date) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        calendarView.translatesAutoresizingMaskIntoConstraints = false
        calendarView.tintColor = UIColor(red: 0.91, green: 0.29, blue: 1, alpha: 1)
        calendarView.backgroundColor = .black
        calendarView.availableDateRange = DateInterval(
            start: Calendar.current.date(byAdding: .year, value: -5, to: Date()) ?? Date(),
            end: Calendar.current.date(byAdding: .year, value: 5, to: Date()) ?? Date()
        )
        view.addSubview(calendarView)

        NSLayoutConstraint.activate([
            calendarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            calendarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            calendarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            calendarView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        calendarView.selectionBehavior = UICalendarSelectionSingleDate(delegate: self)
    }
}

extension CalendarViewController: UICalendarSelectionSingleDateDelegate {

    func dateSelection(_ selection: UICalendarSelectionSingleDate,
                       didSelectDate dateComponents: DateComponents?) {

        guard let date = dateComponents?.date else { return }

        dismiss(animated: true) {
            self.onDateSelected?(date)
        }
    }
}
