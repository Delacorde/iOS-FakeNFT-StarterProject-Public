@testable import FakeNFT
import XCTest

final class FakeNFTCatalogTests: XCTestCase {
    func testSuccessLoadCollections(){
        let service = CatalogServiceImpl(networkClient: StubNetworkClient(emulateError: false))
        let presenter = CatalogPresenter(service: service)
        let spy = LoadingStateViewSpy()
        presenter.stateView = spy
        
        presenter.loadCollections()
        
        XCTAssertEqual(presenter.collectionsCount, 3)
        XCTAssertEqual(spy.states, [.loading, .success])
    }
    
    func testFailureLoadCollections(){
        let service = CatalogServiceImpl(networkClient: StubNetworkClient(emulateError: true))
        let presenter = CatalogPresenter(service: service)
        let spy = LoadingStateViewSpy()
        presenter.stateView = spy
        
        presenter.loadCollections()
        
        XCTAssertEqual(presenter.collectionsCount, 0)
        XCTAssertEqual(spy.states, [.loading, .error("Не удалось загрузить данные")])
    }
    
    func testSortByNameCollection(){
        let service = CatalogServiceImpl(networkClient: StubNetworkClient(emulateError: false))
        let presenter = CatalogPresenter(service: service)
        
        presenter.sortCollections(by: .name)
        presenter.loadCollections()
        
        let titles = (0..<presenter.collectionsCount).map {
            presenter.collectionModel(at: IndexPath(row: $0, section: 0)).title
        }
        
        XCTAssertEqual(titles, ["alpha", "Beta", "Gamma"])
    }
    
    func testSortByCountCollection(){
        let service = CatalogServiceImpl(networkClient: StubNetworkClient(emulateError: false))
        let presenter = CatalogPresenter(service: service)
        
        presenter.sortCollections(by: .nftCount)
        presenter.loadCollections()
        
        let titles = (0..<presenter.collectionsCount).map {
            presenter.collectionModel(at: IndexPath(row: $0, section: 0)).title
        }
        
        XCTAssertEqual(titles, ["Beta", "Gamma", "alpha"])
    }
}
