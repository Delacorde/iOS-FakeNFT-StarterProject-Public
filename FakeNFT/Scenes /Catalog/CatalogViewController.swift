import Foundation
import UIKit

final class CatalogViewController: UIViewController{
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI(){
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "sort icon"),
            style: .plain,
            target: self,
            action: #selector(mockFunc))
        // TODO: Пока не видит цвета исправить на потом
        navigationItem.rightBarButtonItem?.tintColor = .black
    }
    
    @objc func mockFunc(){
        
    }
}
