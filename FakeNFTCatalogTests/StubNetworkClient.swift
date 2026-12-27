@testable import FakeNFT
import Foundation

struct StubNetworkClient: NetworkClient{
    
    enum TestError: Error {
        case test
    }
    
    var emulateError: Bool
    
    func send<T>(request: any FakeNFT.NetworkRequest, type: T.Type, completionQueue: DispatchQueue, onResponse: @escaping (Result<T, any Error>) -> Void) -> (any FakeNFT.NetworkTask)? where T : Decodable {
        if emulateError{
            onResponse(.failure(TestError.test))
            return nil
        }
        do{
            let model = try JSONDecoder().decode(T.self, from: expectedResponse)
            onResponse(.success(model))
        }catch{
            onResponse(.failure(error))
        }
        return nil
    }
    
    func send(request: any FakeNFT.NetworkRequest, completionQueue: DispatchQueue, onResponse: @escaping (Result<Data, any Error>) -> Void) -> (any FakeNFT.NetworkTask)? {
        if emulateError{
            onResponse(.failure(TestError.test))
        }else{
            onResponse(.success(expectedResponse))
        }
        return nil
    }
    
    private var expectedResponse: Data {
            """
            [
              {
                "id": "1",
                "name": "Beta",
                "cover": "https://example.com/beta.png",
                "nfts": ["a", "b", "c"],
                "description": "desc",
                "author": "Author 1"
              },
              {
                "id": "2",
                "name": "alpha",
                "cover": "https://example.com/alpha.png",
                "nfts": ["d"],
                "description": "desc",
                "author": "Author 2"
              },
              {
                "id": "3",
                "name": "Gamma",
                "cover": "https://example.com/gamma.png",
                "nfts": ["e", "f"],
                "description": "desc",
                "author": "Author 3"
              }
            ]
            """.data(using: .utf8) ?? Data()
        }
    
    
}

final class LoadingStateViewSpy: LoadingStateView {
    private(set) var states: [LoadingState] = []

    func render(state: LoadingState) {
        states.append(state)
    }
}
