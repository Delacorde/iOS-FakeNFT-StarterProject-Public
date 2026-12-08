import Foundation

struct ProfileViewModel: Decodable{
    let name: String
    let description: String
    let avatar: String
    let website: String
    let nfts: [String]
    let likes: [String]
    let id: String
}
