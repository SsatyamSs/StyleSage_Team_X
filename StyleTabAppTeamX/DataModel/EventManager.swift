import Foundation
import CoreData
import UIKit

class EventManager {
    static let shared = EventManager()
    private init() {}

    private var context: NSManagedObjectContext {
        let app = UIApplication.shared.delegate as! AppDelegate
        return app.context
    }

    // ✅ events is now a var array (fixes "get-only property" error)
    var events: [EventModel] {
        get { loadEvents() }
        set { newValue.forEach { saveEvent($0) } }
    }

    private func loadEvents() -> [EventModel] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "Event")
        request.sortDescriptors = [NSSortDescriptor(key: "eventDate", ascending: true)]
        let results = (try? context.fetch(request)) ?? []
        return results.map { obj in
            let statusValue = obj.value(forKey: "status") as? String
            let imageName = obj.value(forKey: "outfitImageName") as? String

            return EventModel(
                title:  obj.value(forKey: "title")       as? String ?? "",
                time:   obj.value(forKey: "outfitNotes") as? String ?? "",
                date:   formatDate(obj.value(forKey: "eventDate") as? Date ?? Date()),
                status: statusValue == "ready" ? .ready : .prepare,
                image:  imageName.flatMap { ImageStorage.loadImage(named: $0) }
            )
        }
    }

    func saveEvent(_ event: EventModel) {
        let eventDate = parseDate(event.date)

        // Use title+time+date as a unique key for planned events.
        let request = NSFetchRequest<NSManagedObject>(entityName: "Event")
        request.predicate = NSPredicate(
            format: "title == %@ AND outfitNotes == %@ AND eventDate == %@",
            event.title,
            event.time,
            eventDate as NSDate
        )
        let existing = try? context.fetch(request)
        let cdEvent  = existing?.first ?? NSEntityDescription.insertNewObject(
            forEntityName: "Event", into: context)

        let savedImageName = event.image.flatMap { ImageStorage.saveImage($0) }

        cdEvent.setValue(UUID(),       forKey: "id")
        cdEvent.setValue(event.title,  forKey: "title")
        cdEvent.setValue(event.time,   forKey: "outfitNotes")
        cdEvent.setValue(eventDate, forKey: "eventDate")
        cdEvent.setValue(event.status == .ready ? "ready" : "prepare", forKey: "status")
        cdEvent.setValue(savedImageName, forKey: "outfitImageName")
        try? context.save()
    }

    func deleteEvent(title: String) {
        let request = NSFetchRequest<NSManagedObject>(entityName: "Event")
        request.predicate = NSPredicate(format: "title == %@", title)
        if let obj = try? context.fetch(request).first {
            context.delete(obj)
            try? context.save()
        }
    }

    // MARK: - Date Helpers
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: date)
    }

    private func parseDate(_ string: String) -> Date {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        guard let parsedDate = f.date(from: string) else { return Date() }

        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        var components = calendar.dateComponents([.month, .day], from: parsedDate)
        components.year = currentYear
        return calendar.date(from: components) ?? Date()
    }
}
