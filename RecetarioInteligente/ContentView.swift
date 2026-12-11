import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RecipeListView()
                .tabItem {
                    Label("Recetas", systemImage: "fork.knife")
                }

            FavoritesView()
                .tabItem {
                    Label("Favoritos", systemImage: "heart.fill")
                }

            RandomRecipeView()
                .tabItem {
                    Label("Al azar", systemImage: "shuffle")
                }
        }
        .tint(.orange)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
