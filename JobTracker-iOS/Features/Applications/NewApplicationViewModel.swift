import Foundation

@Observable
@MainActor
final class NewApplicationViewModel {
    private let existingApplication: JobApplication?

    var step = 0

    var companyName = ""
    var jobTitle = ""
    var offerURL = ""
    var status: ApplicationStatus = .toApply

    var location = ""
    var contractType = ""
    var salary = ""
    var priority: ApplicationPriority = .medium
    var nextFollowUpAt: Date?

    var notes = ""

    var isSaving = false
    var errorMessage: String?

    var isEditing: Bool {
        existingApplication != nil
    }

    init(application: JobApplication? = nil) {
        existingApplication = application
        guard let application else { return }

        companyName = application.companyName
        jobTitle = application.jobTitle
        offerURL = application.offerURL ?? ""
        status = application.status
        location = application.location ?? ""
        contractType = application.contractType ?? ""
        salary = application.salary ?? ""
        priority = application.priority
        nextFollowUpAt = application.nextFollowUpAt
        notes = application.notes ?? ""
    }

    var canContinueFromStep1: Bool {
        !companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !jobTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func save() async -> JobApplication? {
        errorMessage = nil
        guard let userId = SessionManager.shared.userId else {
            errorMessage = "Non authentifié"
            return nil
        }

        isSaving = true
        defer { isSaving = false }

        let now = Date()
        let id = existingApplication?.id ?? UUID()
        let createdAt = existingApplication?.createdAt ?? now
        let appliedAt = status == .toApply ? nil : existingApplication?.appliedAt ?? now
        let application = JobApplication(
            id: id,
            userId: userId,
            companyName: companyName.trimmingCharacters(in: .whitespacesAndNewlines),
            jobTitle: jobTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            status: status,
            priority: priority,
            location: cleanOptional(location),
            contractType: cleanOptional(contractType),
            salary: cleanOptional(salary),
            offerURL: cleanOptional(offerURL),
            appliedAt: appliedAt,
            nextFollowUpAt: nextFollowUpAt,
            notes: cleanOptional(notes),
            createdAt: createdAt,
            updatedAt: now
        )

        do {
            if isEditing {
                return try await ApplicationService.shared.update(application)
            } else {
                return try await ApplicationService.shared.create(application)
            }
        } catch {
            errorMessage = UserFacingError.message(for: error)
            return nil
        }
    }

    func reset() {
        step = 0
        companyName = ""
        jobTitle = ""
        offerURL = ""
        status = .toApply
        location = ""
        contractType = ""
        salary = ""
        priority = .medium
        nextFollowUpAt = nil
        notes = ""
        errorMessage = nil
    }

    private func cleanOptional(_ value: String) -> String? {
        let cleaned = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }
}
