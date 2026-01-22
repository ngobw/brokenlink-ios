import SwiftUI

// MARK: - Model

struct CardItem: Identifiable, Hashable {
    let id: Int
    let title: String
    let description: String
    let linkTitle: String
    let linkURL: String
}

// MARK: - ContentView (List of 5 cards)

struct ContentView: View {
    private let cards: [CardItem] = [
        CardItem(
            id: 1,
            title: "Card 1",
            description: "Lorem ipsum dolor sit amet, consectetur adipiscing elit.",
            linkTitle: "Google (working)",
            linkURL: "https://google.com"
        ),
        CardItem(
            id: 2,
            title: "Card 2",
            description: "Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
            linkTitle: "Broken (non-existent domain)",
            linkURL: "https://this-link-does-not-exist-12345.com"
        ),
        CardItem(
            id: 3,
            title: "Card 3",
            description: "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.",
            linkTitle: "Apple (working)",
            linkURL: "https://apple.com"
        ),
        CardItem(
            id: 4,
            title: "Card 4",
            description: "Duis aute irure dolor in reprehenderit in voluptate velit esse cillum.",
            linkTitle: "Broken (invalid URL format)",
            linkURL: "https://totallynotworking"
        ),
        CardItem(
            id: 5,
            title: "Card 5",
            description: "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia.",
            linkTitle: "Broken (example)",
            linkURL: "https://broken.example"
        )
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(cards) { card in
                            NavigationLink(value: card) {
                                CardRowView(title: card.title, subtitle: card.description)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Cards")
            .navigationDestination(for: CardItem.self) { card in
                CardDetailView(card: card)
            }
        }
    }
}

// MARK: - Card UI (Row)

struct CardRowView: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(radius: 4)
        )
    }
}

// MARK: - Detail Page

struct CardDetailView: View {
    let card: CardItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(card.title)
                    .font(.largeTitle).bold()

                Text("""
                Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer nec odio. Praesent libero.
                Sed cursus ante dapibus diam. Sed nisi. Nulla quis sem at nibh elementum imperdiet.
                Duis sagittis ipsum. Praesent mauris.
                """)
                .font(.body)

                // Link (working or broken, depending on the card)
                if let url = URL(string: card.linkURL) {
                    Link(card.linkTitle, destination: url)
                        .font(.headline)
                } else {
                    Text("Link is invalid: \(card.linkURL)")
                        .foregroundStyle(.red)
                }

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    ContentView()
}
