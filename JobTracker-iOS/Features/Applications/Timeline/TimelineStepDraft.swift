import Foundation

/// An editable working copy of a `TimelineStep`, used by the step editor sheet before
/// the values are committed back to a real `TimelineStep`.
struct TimelineStepDraft: Identifiable {
    let id: UUID
    let applicationId: UUID
    let createdAt: Date
    var title: String
    var date: Date
    var time: String
    var notes: String
    var status: StepStatus
    var order: Int

    init(applicationId: UUID, title: String, status: StepStatus, order: Int) {
        id = UUID()
        self.applicationId = applicationId
        createdAt = Date()
        self.title = title
        date = Date()
        time = ""
        notes = ""
        self.status = status
        self.order = order
    }

    init(step: TimelineStep) {
        id = step.id
        applicationId = step.applicationId
        createdAt = step.createdAt
        title = step.title
        date = step.date
        time = step.time ?? ""
        notes = step.notes ?? ""
        status = step.status
        order = step.order
    }

    var step: TimelineStep {
        TimelineStep(
            id: id,
            applicationId: applicationId,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            date: date,
            time: clean(time),
            notes: clean(notes),
            status: status,
            order: order,
            createdAt: createdAt
        )
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func clean(_ value: String) -> String? {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }
}
