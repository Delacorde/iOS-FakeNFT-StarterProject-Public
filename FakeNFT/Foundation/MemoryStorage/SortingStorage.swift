import Foundation

final class SortingStorage{
    private let storage = UserDefaults.standard
    private let key = "catalogSortType"
    
    var sortType: CollectionsSortType{
        get{
            guard let rawValue = storage.string(forKey: key),
                  let type = CollectionsSortType(rawValue: rawValue)
            else{
                return .nftCount
            }
            return type
        }
        set{
            storage.set(newValue.rawValue, forKey: key)
        }
    }
}
