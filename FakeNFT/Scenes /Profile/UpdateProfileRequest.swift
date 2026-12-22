import Foundation

struct UpdateProfileDto: Dto {
    let likes: [String]? 
    let name: String?
    let description: String?
    let avatar: String?
    let website: String?

    func asDictionary() -> [String: String] {
        var dictionary: [String: String] = [:]

        if let name = name {
            dictionary["name"] = name
        }

        if let description = description {
            dictionary["description"] = description
        }

        if let avatar = avatar {
            dictionary["avatar"] = avatar
        }

        if let website = website {
            dictionary["website"] = website
        }
        
        if let likes = likes {
            dictionary["likes"] = likes.joined(separator: ",")
        }

        return dictionary
    }
}

struct UpdateProfileRequest: NetworkRequest {

    private let body: UpdateProfileDto

    init(body: UpdateProfileDto) {
        self.body = body
    }

    var endpoint: URL? {
        URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")
    }

    var httpMethod: HttpMethod {
        .put
    }

    var dto: Dto? {
        body
    }
}
