import CoreData


struct PersistenceController {
    static let shared = PersistenceController()

    /// Instancia en memoria para los #Preview (no toca los datos reales).
    static let preview = PersistenceController(inMemory: true)

    let container: NSPersistentContainer

    var context: NSManagedObjectContext {
        container.viewContext
    }

    init(inMemory: Bool = false) {
        // Debe coincidir con el nombre del archivo RecetarioModel.xcdatamodeld
        container = NSPersistentContainer(name: "RecetarioModel")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Error al cargar Core Data: \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        // Si se guarda dos veces el mismo idMeal, se queda con el más reciente
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

 	

    func guardarContexto() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Error al guardar en Core Data: \(error.localizedDescription)")
        }
    }

 

    func guardarReceta(_ meal: Meal) {
        guard !estaGuardada(idMeal: meal.idMeal) else { return }

        let receta = RecetaFavorita(context: context)
        receta.idMeal = meal.idMeal
        receta.strMeal = meal.strMeal
        receta.strMealThumb = meal.strMealThumb
        receta.strInstructions = meal.strInstructions

        guardarContexto()
    }



    func eliminarReceta(idMeal: String) {
        let request: NSFetchRequest<RecetaFavorita> = RecetaFavorita.fetchRequest()
        request.predicate = NSPredicate(format: "idMeal == %@", idMeal)

        do {
            let resultados = try context.fetch(request)
            resultados.forEach { context.delete($0) }
            guardarContexto()
        } catch {
            print("Error al eliminar receta: \(error.localizedDescription)")
        }
    }


    func estaGuardada(idMeal: String) -> Bool {
        let request: NSFetchRequest<RecetaFavorita> = RecetaFavorita.fetchRequest()
        request.predicate = NSPredicate(format: "idMeal == %@", idMeal)
        request.fetchLimit = 1

        do {
            return try context.count(for: request) > 0
        } catch {
            print("Error al comprobar receta: \(error.localizedDescription)")
            return false
        }
    }

  

    func obtenerRecetas() -> [RecetaFavorita] {
        let request: NSFetchRequest<RecetaFavorita> = RecetaFavorita.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "strMeal", ascending: true)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error al obtener recetas: \(error.localizedDescription)")
            return []
        }
    }
}
