import Foundation

protocol ProfileService{
    func loadProfile(completion: @escaping (Result<Profile, Error>) -> Void
    )
    func updateProfile(_ dto: UpdateProfileDto, completion: @escaping (Result<Profile, Error>)-> Void
    )
    func loadNFT(id: String, completion: @escaping (Result<ProfileNFT, Error>) -> Void
    )
}
final class ProfileServiceImpl: ProfileService{
    private let networkClient: NetworkClient
    
    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }
    func loadProfile(completion: @escaping (Result <Profile, Error>) -> Void
    ){
        let request = ProfileRequest()
        
        networkClient.send(
            request: request,
            type: Profile.self,
            onResponse: completion
        )
    }
    
    func updateProfile(
        _ dto: UpdateProfileDto,
        completion: @escaping (Result<Profile, Error>) -> Void
    ) {
        let request = UpdateProfileRequest(body: dto)
        
        networkClient.send(
            request: request,
            type: Profile.self,
            onResponse: completion
        )
    }
    func loadNFT(id: String, completion: @escaping (Result<ProfileNFT, Error>) -> Void
    ){
        let request = ProfileNFTRequest(id: id)
        
        networkClient.send(
            request: request,
            type: ProfileNFT.self,
            onResponse: completion
            )
    }
}
