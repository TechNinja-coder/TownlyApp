import SwiftUI
import Supabase

struct ReportsHomeView: View {
    @State private var selectedCategory: ReportCategory?
    @State private var welcomeName = "there"
    @State private var hasLoadedWelcomeName = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header
                    reportPrompt
                    reportGrid
                    otherIssueButton
                }
                .padding(20)
            }
            .background(Color.townlyBackground)
            .sheet(item: $selectedCategory) { category in
                ReportDraftView(category: category)
                    .presentationDetents([.medium])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your neighborhood")
                        .font(.headline)
                        .foregroundStyle(Color.townlyMutedText)

                    Text("See it. Report it.")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.townlyNavy)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.townlySky)
                        .frame(width: 52, height: 52)

                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.townlyBlue)
                }
            }

            HStack(spacing: 12) {
                Image(systemName: "hand.wave.fill")
                    .font(.title3)
                    .foregroundStyle(Color.townlyTeal)

                Text("Welcome \(welcomeName)")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.townlyNavy)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.townlySky.opacity(0.9), Color.white],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
        }
        .onAppear {
            guard !hasLoadedWelcomeName else { return }
            Task {
                await loadWelcomeName()
            }
        }
    }

    private func loadWelcomeName() async {
        do {
            let client = try SupabaseConfiguration.makeClient()
            let session = try await client.auth.session

            let profile: [UserProfile] = try await client
                .from("User")
                .select()
                .eq("user_id", value: session.user.id)
                .execute()
                .value

            if let firstProfile = profile.first,
               let savedName = firstProfile.name,
               !savedName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let cleanedName = savedName.trimmingCharacters(in: .whitespacesAndNewlines)
                welcomeName = String(cleanedName.split(separator: " ").first ?? Substring(cleanedName))
            }
        } catch {
            welcomeName = "there"
        }

        hasLoadedWelcomeName = true
    }

    private var reportPrompt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What needs attention?")
                .font(.title2.bold())
                .foregroundStyle(Color.townlyNavy)

            Text("Choose a report type and help your city respond faster.")
                .font(.subheadline)
                .foregroundStyle(Color.townlyMutedText)
        }
    }

    private var reportGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 14),
                GridItem(.flexible(), spacing: 14)
            ],
            spacing: 14
        ) {
            ForEach(ReportCategory.all) { category in
                Button {
                    selectedCategory = category
                } label: {
                    ReportCategoryCard(category: category)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var otherIssueButton: some View {
        Button {
            selectedCategory = ReportCategory(
                id: "other",
                title: "Something Else",
                subtitle: "Start a new report",
                symbol: "plus"
            )
        } label: {
            Label("Report another issue", systemImage: "plus.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .tint(Color.townlyBlue)
    }
}

private struct ReportCategoryCard: View {
    let category: ReportCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: category.symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color.townlyBlue)
                .frame(width: 46, height: 46)
                .background(
                    Color.townlyBlue.opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )

            Spacer(minLength: 0)

            Text(category.title)
                .font(.headline)
                .foregroundStyle(Color.townlyNavy)
                .multilineTextAlignment(.leading)

            Text(category.subtitle)
                .font(.caption)
                .foregroundStyle(Color.townlyMutedText)
        }
        .frame(maxWidth: .infinity, minHeight: 158, alignment: .leading)
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.white, Color.townlySky.opacity(0.25)],
                startPoint: .top,
                endPoint: .bottom
            ),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .shadow(color: Color.townlyNavy.opacity(0.08), radius: 14, y: 6)
    }
}

private struct ReportDraftView: View {
    @Environment(\.dismiss) private var dismiss

    let category: ReportCategory
    @State private var name: String
    @State private var description = ""
    @State private var location = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    init(category: ReportCategory) {
        self.category = category
        _name = State(initialValue: category.title)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Issue details") {
                    Label(category.subtitle, systemImage: category.symbol)
                        .foregroundStyle(Color.townlyBlue)

                    TextField("Report name", text: $name)
                    TextField("Where is it?", text: $location)

                    TextEditor(text: $description)
                        .frame(minHeight: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button {
                        Task { await submitReport() }
                    } label: {
                        if isSubmitting {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Label("Submit report", systemImage: "paperplane.fill")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(isSubmitting)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color.townlyBlue)
                }
            }
            .navigationTitle("New report")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func submitReport() async {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty, !trimmedDescription.isEmpty, !trimmedLocation.isEmpty else {
            errorMessage = "Please complete the report name, details, and location before submitting."
            return
        }

        isSubmitting = true
        errorMessage = nil

        do {
            let client = try SupabaseConfiguration.makeClient()

            do {
                _ = try await client.auth.session
            } catch {
                _ = try await client.auth.signInAnonymously()
            }

            let session = try await client.auth.session
            let profile = ReportUserProfile(
                user_id: session.user.id,
                email: session.user.email ?? "\(session.user.id)@anonymous.local",
                phone: nil,
                active: true,
                name: nil
            )

            try await client
                .from("User")
                .upsert(profile, onConflict: "user_id")
                .execute()

            let report = ReportRecord(
                id: UUID(),
                created_at: ISO8601DateFormatter().string(from: Date()),
                user_id: session.user.id,
                name: trimmedName,
                description: trimmedDescription,
                location: trimmedLocation,
                is_resolved: false,
                resolved_at: nil
            )

            try await client
                .from("Reports")
                .insert(report)
                .execute()

            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }

        isSubmitting = false
    }
}

private struct UserProfile: Decodable {
    let user_id: UUID
    let name: String?
}

private struct ReportUserProfile: Encodable {
    let user_id: UUID
    let email: String
    let phone: String?
    let active: Bool
    let name: String?
}

private struct ReportRecord: Encodable {
    let id: UUID
    let created_at: String
    let user_id: UUID
    let name: String
    let description: String
    let location: String
    let is_resolved: Bool
    let resolved_at: String?
}

#Preview {
    ReportsHomeView()
}
