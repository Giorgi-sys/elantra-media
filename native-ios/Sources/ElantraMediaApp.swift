import SwiftUI
import SafariServices

@main
struct ElantraMediaApp: App {
    var body: some Scene {
        WindowGroup { HomeView() }
    }
}

struct BrowserDestination: Identifiable {
    let id = UUID()
    let url: URL
}

struct SafariSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct HomeView: View {
    @State private var input = ""
    @State private var destination: BrowserDestination?
    @State private var invalidAddress = false
    @AppStorage("savedLinks") private var savedLinks = ""

    private var favorites: [String] {
        savedLinks.split(separator: "\n").map(String.init)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("ELANTRA").font(.system(size: 13, weight: .semibold)).tracking(5)
                            .foregroundStyle(.secondary)
                        Text("Media").font(.system(size: 42, weight: .bold, design: .rounded))
                        Text("Браузер и видео на iPhone").foregroundStyle(.secondary)
                    }
                    HStack {
                        TextField("Ссылка или поисковый запрос", text: $input)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .onSubmit { openSearch() }
                            .padding(14)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                        Button(action: openSearch) {
                            Image(systemName: "arrow.right").font(.headline).padding(14)
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityLabel("Открыть")
                    }
                    HStack(spacing: 12) {
                        tile("YouTube", icon: "play.rectangle.fill", color: .red) {
                            if input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                open(URL(string: "https://www.youtube.com")!)
                            } else {
                                open(queryURL(host: "www.youtube.com", path: "/results", name: "search_query", value: input))
                            }
                        }
                        tile("Браузер", icon: "globe", color: .blue) { openSearch() }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Избранное").font(.title2.bold())
                            Spacer()
                            Button("Добавить ссылку") { saveLink() }
                                .font(.subheadline)
                        }
                        if favorites.isEmpty {
                            Text("Введи адрес сайта и добавь его в избранное.")
                                .foregroundStyle(.secondary).font(.subheadline)
                        }
                        ForEach(favorites, id: \.self) { link in
                            HStack {
                                Button {
                                    if let url = webURL(link) { open(url) }
                                } label: {
                                    Label(link, systemImage: "bookmark")
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                Button(role: .destructive) {
                                    savedLinks = favorites.filter { $0 != link }.joined(separator: "\n")
                                } label: { Image(systemName: "trash") }
                                .accessibilityLabel("Удалить ссылку")
                            }
                            .padding(12)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    Label("Просмотр видео только на телефоне, вне управления автомобилем. CarPlay не поддерживается этой сборкой.", systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(item: $destination) { SafariSheet(url: $0.url).ignoresSafeArea() }
        .alert("Неверный адрес", isPresented: $invalidAddress) {
            Button("OK", role: .cancel) {}
        } message: { Text("Введите ссылку HTTP или HTTPS.") }
    }

    private func tile(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: icon).font(.system(size: 28)).foregroundStyle(color)
                Text(title).font(.headline).foregroundStyle(Color.primary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private func webURL(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains(where: { $0.isWhitespace }) else { return nil }
        let candidate = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard let url = URL(string: candidate),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let host = url.host, host.contains("."),
              url.user == nil, url.password == nil else { return nil }
        return url
    }

    private func queryURL(host: String, path: String, name: String, value: String) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        components.path = path
        components.queryItems = [URLQueryItem(name: name, value: value)]
        return components.url
    }

    private func open(_ url: URL?) {
        if let url { destination = BrowserDestination(url: url) }
        else { invalidAddress = true }
    }

    private func openSearch() {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { open(URL(string: "https://www.google.com")) }
        else if let url = webURL(trimmed) { open(url) }
        else if trimmed.contains("://") { invalidAddress = true }
        else { open(queryURL(host: "www.google.com", path: "/search", name: "q", value: trimmed)) }
    }

    private func saveLink() {
        guard let url = webURL(input) else { invalidAddress = true; return }
        let link = url.absoluteString
        if !favorites.contains(link) {
            savedLinks = (favorites + [link]).joined(separator: "\n")
        }
    }
}
