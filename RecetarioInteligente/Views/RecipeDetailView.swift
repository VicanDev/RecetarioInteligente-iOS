import SwiftUI

struct RecipeDetailView: View {
    let meal: Meal

    private let persistence = PersistenceController.shared
    @State private var isFavorite: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                mealImage

                Text(meal.strMeal)
                    .font(.title)
                    .bold()

                HStack(spacing: 8) {
                    if let category = meal.strCategory, !category.isEmpty {
                        Text(category)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.15))
                            .foregroundStyle(.orange)
                            .clipShape(Capsule())
                    }

                    if let area = meal.strArea, !area.isEmpty {
                        Text(area)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                favoriteButton

                Text("Ingredientes")
                    .font(.title3)
                    .bold()

                VStack(spacing: 8) {
                    ForEach(meal.ingredients) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text(item.measure)
                                .foregroundStyle(.secondary)
                        }
                        Divider()
                    }
                }

                Text("Preparación")
                    .font(.title3)
                    .bold()

                Text(meal.strInstructions ?? "Sin instrucciones disponibles.")
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            isFavorite = persistence.estaGuardada(idMeal: meal.idMeal)
        }
    }

    // MARK: - Partes de la pantalla

    private var mealImage: some View {
        Group {
            if let thumbUrl = meal.strMealThumb, let url = URL(string: thumbUrl) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else if phase.error != nil {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.gray)
                    } else {
                        ProgressView()
                    }
                }
            } else {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var favoriteButton: some View {
        Button {
            toggleFavorite()
        } label: {
            HStack {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                Text(isFavorite ? "Guardada en Favoritos" : "Guardar en Favoritos")
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(isFavorite ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
            .foregroundStyle(isFavorite ? .red : .orange)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Acciones

    private func toggleFavorite() {
        if isFavorite {
            persistence.eliminarReceta(idMeal: meal.idMeal)
        } else {
            persistence.guardarReceta(meal)
        }
        isFavorite = persistence.estaGuardada(idMeal: meal.idMeal)
    }
}

#Preview {
    let json = """
    {
      "idMeal": "52772",
      "strMeal": "Teriyaki Chicken Casserole",
      "strCategory": "Chicken",
      "strArea": "Japanese",
      "strInstructions": "Preheat oven to 350 degrees F. Mix everything and bake.",
      "strMealThumb": "https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg",
      "strIngredient1": "soy sauce",
      "strMeasure1": "3/4 cup",
      "strIngredient2": "water",
      "strMeasure2": "1/2 cup"
    }
    """
    let meal = try! JSONDecoder().decode(Meal.self, from: Data(json.utf8))
    NavigationStack {
        RecipeDetailView(meal: meal)
    }
}
