import Foundation

protocol CatalogService{
    func loadCollections(completion: @escaping CollectionsCompletion)
    func loadCollection(id: String, completion: @escaping CollectionCompletion)
    func loadProfile(completion: @escaping ProfileCompletion)
    func loadOrder(completion: @escaping OrderCompletion)
    func addLike(id: String, completion: @escaping ProfileCompletion)
    func removeLike(id: String, completion: @escaping ProfileCompletion)
    func addToCart(id: String, completion: @escaping OrderCompletion)
    func removeFromCart(id: String, completion: @escaping OrderCompletion)
}
