import Foundation

@Observable
final class NewApplicationViewModel {
    var step = 0

    var companyName = ""
    var jobTitle = ""
    var offerURL = ""
    var status: ApplicationStatus = .toApply

    var location = ""
    var contractType = ""
    var priority: ApplicationPriority = .medium
    var nextFollowUpAt: Date?

    var notes = ""

    var isSaving = false
    var errorMessage: String?

    var canContinueFromStep1: Bool {
        !companyName.isEmpty && !jobTitle.isEmpty
    }

    func save() async -> Bool {
        guard let userId = SessionManager.shared.userId else {
            errorMessage = "Non authentifié"
            return false
        }

        isSaving = true
        defer { isSaving = false }

        let now = Date()
        let application = JobApplication(
            id: UUID(),
            userId: userId,
            companyName: companyName,
            jobTitle: jobTitle,
            status: status,
            priority: priority,
            location: location.isEmpty ? nil : location,
            contractType: contractType.isEmpty ? nil : contractType,
            salary: nil,
            offerURL: offerURL.isEmpty ? nil : offerURL,
            appliedAt: status == .toApply ? nil : now,
            nextFollowUpAt: nextFollowUpAt,
            notes: notes.isEmpty ? nil : notes,
            createdAt: now,
            updatedAt: now
        )

        do {
            _ = try await ApplicationService.shared.create(application)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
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
        priority = .medium
        nextFollowUpAt = nil
        notes = ""
        errorMessage = nil
    }
}
