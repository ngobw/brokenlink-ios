import SwiftUI
import WebKit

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

// MARK: - WebView Wrapper

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // If you want to reload when url changes, you can do:
        // uiView.load(URLRequest(url: url))
    }
}

// MARK: - WebView Screen (for sheet)

struct WebViewScreen: View {
    let url: URL
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            WebView(url: url)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

// Add this helper type somewhere in the file (above CardDetailView is fine)
struct WebLink: Identifiable {
    let id = UUID()
    let url: URL
    let title: String
}

// MARK: - Detail Page

struct CardDetailView: View {
    let card: CardItem

    @State private var selectedLink: WebLink? = nil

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

                // Open link in WebView (sheet)
                if let url = URL(string: card.linkURL) {
                    Button {
                        selectedLink = WebLink(url: url, title: card.linkTitle)
                    } label: {
                        Text(card.linkTitle)
                            .font(.headline)
                            .foregroundStyle(.blue)
                    }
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
        .sheet(item: $selectedLink) { link in
            WebViewScreen(url: link.url, title: link.title)
        }
    }
}

#Preview {
    ContentView()
}
