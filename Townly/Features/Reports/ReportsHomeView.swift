import SwiftUI

struct ReportsHomeView: View {
    @State private var selectedCategory: ReportCategory?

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
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Your neighborhood")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.townlyMutedText)

                Text("See it. Report it.")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.townlyNavy)
            }

            Spacer()

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 38))
                .foregroundStyle(Color.townlyBlue)
        }
    }

    private var reportPrompt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What needs attention?")
                .font(.title2.bold())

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
        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.townlyNavy.opacity(0.08), radius: 14, y: 6)
    }
}

private struct ReportDraftView: View {
    @Environment(\.dismiss) private var dismiss

    let category: ReportCategory
    @State private var locationDescription = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Start your (category.title.lowercased()) report") {
                    Label(category.subtitle, systemImage: category.symbol)
                        .foregroundStyle(Color.townlyBlue)

                    TextField("Where is it?", text: $locationDescription, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section {
                    Button("Continue") {
                        dismiss()
                    }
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
}

#Preview {
    ReportsHomeView()
}
