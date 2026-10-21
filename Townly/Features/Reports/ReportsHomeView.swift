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
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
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
    @FocusState private var focusedField: ReportField?

    private enum ReportField: Hashable {
        case name
        case location
        case description
    }

    init(category: ReportCategory) {
        self.category = category
        _name = State(initialValue: category.title)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    reportHeader

                    VStack(alignment: .leading, spacing: 18) {
                        fieldLabel("Report title")
                        TextField("Give the issue a short name", text: $name)
                            .textInputAutocapitalization(.sentences)
                            .submitLabel(.next)
                            .focused($focusedField, equals: .name)
                            .onSubmit { focusedField = .location }
                            .reportInputStyle(symbol: "text.alignleft")

                        fieldLabel("Location")
                        TextField(locationPrompt, text: $location, axis: .vertical)
                            .lineLimit(1...3)
                            .textInputAutocapitalization(.words)
                            .submitLabel(.next)
                            .focused($focusedField, equals: .location)
                            .onSubmit { focusedField = .description }
                            .reportInputStyle(symbol: "mappin.and.ellipse")

                        fieldLabel("What happened?")
                        ZStack(alignment: .topLeading) {
                            if description.isEmpty {
                                Text(descriptionPrompt)
                                    .font(.body)
                                    .foregroundStyle(Color.townlyMutedText.opacity(0.72))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 16)
                                    .allowsHitTesting(false)
                            }

                            TextEditor(text: $description)
                                .font(.body)
                                .scrollContentBackground(.hidden)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 8)
                                .frame(minHeight: 132)
                                .focused($focusedField, equals: .description)
                        }
                        .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.townlyNavy.opacity(0.10), lineWidth: 1)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(.red)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.townlyBackground)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                submitBar
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") {
                        dismiss()
                    }
                    .labelStyle(.iconOnly)
                    .tint(Color.townlyMutedText)
                    .accessibilityLabel("Close report form")
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
            }
            .toolbarTitleDisplayMode(.inline)
            .navigationTitle("New report")
        }
    }

    private var reportHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: category.symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color.townlyBlue)
                .frame(width: 54, height: 54)
                .background(Color.townlySky, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(category.title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.townlyNavy)
                    .fixedSize(horizontal: false, vertical: true)

                Text(category.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.townlyMutedText)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var submitBar: some View {
        Button {
            Task { await submitReport() }
        } label: {
            HStack(spacing: 10) {
                if isSubmitting {
                    ProgressView().tint(.white)
                    Text("Submitting…")
                } else {
                    Text("Submit report")
                    Image(systemName: "arrow.right")
                }
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [Color.townlyBlue, Color.townlyTeal],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .disabled(isSubmitting)
        .accessibilityHint("Saves this report for your neighborhood")
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 10)
        .background(.regularMaterial)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.townlyNavy.opacity(0.08))
                .frame(height: 1)
        }
    }

    private func fieldLabel(_ title: String) -> some View {
        HStack(spacing: 4) {
            Text(title)
                .foregroundStyle(Color.townlyNavy)
            Text("Required")
                .font(.caption)
                .foregroundStyle(Color.townlyMutedText)
        }
        .font(.subheadline.weight(.semibold))
        .padding(.top, 4)
    }

    private var locationPrompt: String {
        switch category.id {
        case "signal": "Street or intersection near the signal"
        case "animal": "Street, park, or nearby landmark"
        case "sidewalk": "Street address or nearby intersection"
        default: "Street address, intersection, or landmark"
        }
    }

    private var descriptionPrompt: String {
        switch category.id {
        case "pothole": "Describe its size, position, and any safety concern..."
        case "signal": "Which signal is affected? Is it out, damaged, or showing the wrong light?"
        case "trash": "What needs clearing, and how much is there?"
        case "animal": "Describe the animal and where it was seen."
        case "sidewalk": "Describe the obstruction or damage and who may be affected."
        case "lighting": "Is the light out, flickering, or damaged? Add any safety details."
        default: "Share the details that will help the city respond."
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

private extension View {
    func reportInputStyle(symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(Color.townlyBlue)
                .frame(width: 20)

            self
        }
        .font(.body)
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.townlyNavy.opacity(0.10), lineWidth: 1)
        }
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
