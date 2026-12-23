import SwiftUI

struct Tache: Codable, Identifiable {
    var id: String = UUID().uuidString
    var nom: String
    var fait: Bool = false
}

struct Perso: Codable, Identifiable {
    var id: String = UUID().uuidString
    var nom: String
    var couleur: String
    var rarete: String
}

final class Store: ObservableObject {
    @Published var taches: [Tache] { didSet { sauver(taches, "taches") } }
    @Published var persos: [Perso] { didSet { sauver(persos, "persos") } }

    init() {
        let base: [Tache] = [Tache(nom: "Missions du jour"), Tache(nom: "Événements"), Tache(nom: "PvP")]
        taches = Store.lire("taches") ?? base
        persos = Store.lire("persos") ?? []
    }

    static func lire<T: Decodable>(_ cle: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: cle) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    func sauver<T: Encodable>(_ valeur: T, _ cle: String) {
        UserDefaults.standard.set(try? JSONEncoder().encode(valeur), forKey: cle)
    }

    func nouveauJour() {
        let jour: String = Date().formatted(date: .numeric, time: .omitted)
        if UserDefaults.standard.string(forKey: "jour") == jour { return }
        for i in taches.indices { taches[i].fait = false }
        UserDefaults.standard.set(jour, forKey: "jour")
    }
}

struct FarmView: View {
    @ObservedObject var store: Store
    @State private var texte: String = ""

    var body: some View {
        List {
            ForEach($store.taches) { $t in
                Toggle(t.nom, isOn: $t.fait)
            }
            .onDelete { store.taches.remove(atOffsets: $0) }
            TextField("Nouvelle tâche", text: $texte)
                .onSubmit(ajouter)
        }
    }

    private func ajouter() {
        if texte.isEmpty { return }
        store.taches.append(Tache(nom: texte))
        texte = ""
    }
}

struct PersosView: View {
    @ObservedObject var store: Store
    @State private var nom: String = ""
    @State private var couleur: String = "RED"
    @State private var rarete: String = "SP"
    private let couleurs: [String] = ["RED", "YEL", "PUR", "GRN", "BLU", "LGT", "DRK"]
    private let raretes: [String] = ["HE", "EX", "SP", "LL", "UL"]

    var body: some View {
        List {
            formulaire
            ForEach(store.persos) { p in
                Text(p.nom + " • " + p.couleur + " • " + p.rarete)
            }
            .onDelete { store.persos.remove(atOffsets: $0) }
        }
    }

    @ViewBuilder private var formulaire: some View {
        TextField("Nom du perso", text: $nom)
        Picker("Couleur", selection: $couleur) {
            ForEach(couleurs, id: \.self) { Text($0) }
        }
        Picker("Rareté", selection: $rarete) {
            ForEach(raretes, id: \.self) { Text($0) }
        }
        Button("Ajouter", action: ajouter)
    }

    private func ajouter() {
        if nom.isEmpty { return }
        store.persos.append(Perso(nom: nom, couleur: couleur, rarete: rarete))
        nom = ""
    }
}

struct ContentView: View {
    @StateObject private var store = Store()
    @Environment(\.scenePhase) private var phase

    var body: some View {
        TabView {
            FarmView(store: store)
                .tabItem { Label("Farm", systemImage: "checklist") }
            PersosView(store: store)
                .tabItem { Label("Persos", systemImage: "person.3") }
        }
        .onAppear { store.nouveauJour() }
        .onChange(of: phase) { _ in store.nouveauJour() }
    }
}

@main
struct AptrexFarmApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
