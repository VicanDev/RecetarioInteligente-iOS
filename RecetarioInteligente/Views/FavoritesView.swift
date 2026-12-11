import SwiftUI
import CoreData

struct FavoritesView: View {
    private let persistence = PersistenceController.shared

    // Lee las recetas guardadas en Core Data y se actualiza solo cuando cambian
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(key: "strMeal", ascending: true)]
    ) private var favoritos: FetchedResults<RecetaFavorita>

    var body: some View {
        NavigationStack {
            Group {
                if favoritos.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundStyle(.gray)
                        Text("Aún no tienes favoritos")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Text("Guarda recetas desde su detalle y aparecerán aquí.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(favoritos, id: \.objectID) { receta in
                            NavigationLink {
                                FavoriteDetailLoader(idMeal: receta.idMeal ?? "")
                            } label: {
                                FavoriteRow(receta: receta)
                            }
                        }
                        .onDelete(perform: eliminar)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Mis Favoritos")
        }
    }

    // Borrar con deslizar a la izquierda
    private func eliminar(at offsets: IndexSet) {
        for index in offsets {
            if let id = favoritos[index].idMeal {
                persistence.eliminarReceta(idMeal: id)
            }
        }
    }
}

// MARK: - Fila de la lista

private struct FavoriteRow: View {
    let receta: RecetaFavorita

    var body: some View {
        HStack(spacing: 12) {
            if let thumb = receta.strMealThumb, let url = URL(string: thumb) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else if phase.error != nil {
                        Image(systemName: "photo").foregroundStyle(.gray)
                    } else {
                        ProgressView()
                    }
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: "photo")
                    .frame(width: 60, height: 60)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            Text(receta.strMeal ?? "Sin nombre")
                .font(.headline)
                .lineLimit(2)
        }
    }
}

// MARK: - Abre el detalle completo de un favorito
// En Core Data solo se guardan 4 campos, así que para mostrar el detalle
// completo (ingredientes, categoría) se vuelve a pedir la receta por su id.

private struct FavoriteDetailLoader: View {
    let idMeal: String

    @State private var meal: Meal?
    @State private var isLoading = true

    var body: some View {
        Group {
            if let meal {
                RecipeDetailView(meal: meal)
            } else if isLoading {
                ProgressView("Cargando receta...")
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 50))
                        .foregroundStyle(.gray)
                    Text("No se pudo cargar la receta.\nRevisa tu conexión.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .task {
            do {
                meal = try await RecipeService.shared.getRecipeDetail(by: idMeal)
            } catch {
                meal = nil
            }
            isLoading = false
        }
    }
}

#Preview {
    FavoritesView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
