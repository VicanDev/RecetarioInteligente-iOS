import SwiftUI

struct RandomRecipeView: View {
    @State private var meal: Meal?
    @State private var isLoading = false
    @State private var hasError = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if isLoading {
                    ProgressView("Buscando una receta...")
                } else if let meal {
                    NavigationLink(destination: RecipeDetailView(meal: meal)) {
                        RecipeCardView(meal: meal)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                } else if hasError {
                    Text("No se pudo cargar la receta. Revisa tu conexión.")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                } else {
                    Image(systemName: "shuffle.circle")
                        .font(.system(size: 60))
                        .foregroundStyle(.gray)
                }

                Button {
                    Task { await loadRandom() }
                } label: {
                    HStack {
                        Image(systemName: "shuffle")
                        Text("Sorpréndeme")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.orange.opacity(0.15))
                    .foregroundStyle(.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .navigationTitle("Al azar")
            .task {
                if meal == nil { await loadRandom() }
            }
        }
    }

    private func loadRandom() async {
        isLoading = true
        hasError = false
        do {
            meal = try await RecipeService.shared.getRandomRecipe()
        } catch {
            meal = nil
            hasError = true
        }
        isLoading = false
    }
}

#Preview {
    RandomRecipeView()
}
