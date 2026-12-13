import UIKit

final class TestCatalogViewController: UIViewController {

    let servicesAssembly: ServicesAssembly
    let testNftButton = UIButton()

    init(servicesAssembly: ServicesAssembly) {
        self.servicesAssembly = servicesAssembly
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        
        view.addSubview(testNftButton)
        testNftButton.constraintCenters(to: view)
        testNftButton.setTitle(Constants.openNftTitle, for: .normal)
        testNftButton.addTarget(self, action: #selector(showNft), for: .touchUpInside)
        testNftButton.setTitleColor(.systemBlue, for: .normal)
    }

    @objc
    func showNft() {
        let assembly = NftDetailAssembly(servicesAssembler: servicesAssembly)
        let nftInput = NftDetailInput(id: Constants.testNftId)
        let nftViewController = assembly.build(with: nftInput)
        present(nftViewController, animated: true)
    }
 
//    @objc
//    private func testProfilePutRequest(){
//        let url = URL(string: "\(RequestConstants.baseURL)/api/v1/profile/1")!
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = HttpMethod.put.rawValue
//        
//        request.setValue(
//            "application/json",
//            forHTTPHeaderField: "Content-Type"
//        )
//
//        request.setValue(
//            RequestConstants.token,
//            forHTTPHeaderField: "X-Practicum-Mobile-Token"
//        )
//        
//        let body: [String: [String]] = [
//            "likes": ["1", "2", "3"]
//        ]
//        
//        request.httpBody = try? JSONSerialization.data(
//            withJSONObject: body
//        )
//        
//        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//            if let error = error{
//                print(error)
//            }
//            
//            if let response = response as? HTTPURLResponse {
//                print("Status code:", response.statusCode)
//            }
//            
//            if let data {
//                print(String(data: data, encoding: .utf8) ?? "Empty response")
//            }
//        }
//        task.resume()
//    }
}

private enum Constants {
    static let openNftTitle = NSLocalizedString("Catalog.openNft", comment: "")
    static let testNftId = "7773e33c-ec15-4230-a102-92426a3a6d5a"
}
