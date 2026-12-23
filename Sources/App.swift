import SwiftUI

struct Tache: Codable, Identifiable {
    var id = UUID()
    var nom: String
    var fait = false
}

struct Perso: Codable, Identifiable {
    var id = UUID()
    var nom: String
    var couleur: String
    var rarete: String
}

struct Donnees: Codable {
    var taches = [Tache(nom: "Missions du jour"),
                  Tache(nom: "Événements"),
                  Tache(nom: "PvP")]
    var persos: [Perso] = []
    var jour = ""
}

class Store: ObservableObject {
    @Published var d = Donnees() {
        didSet {
            let data = try? JSONEncoder().encode(d)
            UserDefaults.standard.set(data, forKey: "donnees")
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "donnees"),
           let saved = try? JSONDecoder().decode(Donnees.self, from: data) {
            d = saved
        }
    }

    func nouveauJour() {
        let today = Date().formatted(date: .numeric, time: .omitted)
        if d.jour != today {
            for i in d.taches.indices { d.taches[i].fait = false }
            d.jour = today
        }
    }
}

struct ContentView: View {
    @StateObject var store = Store()
    @Environment(\.scenePhase) var phase
    @State var tache = ""
    @State var nom = ""
    @State var couleur = "RED"
    @State var rarete = "SP"

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    ForEach($store.d.taches) { $t in
                        Toggle(t.nom, isOn: $t.fait)
                    }
                    .onDelete { store.d.taches.remove(atOffsets: $0) }
                    TextField("Nouvelle tâche", text: $tache)
                        .onSubmit {
                            if !tache.isEmpty {
                                store.d.taches.append(Tache(nom: tache))
                                tache = ""
                            }
                        }
                }
                .navigationTitle("Farm du jour")
            }
            .tabItem { Label("Farm", systemImage: "checklist") }

            NavigationStack {
                List {
                    Section("
