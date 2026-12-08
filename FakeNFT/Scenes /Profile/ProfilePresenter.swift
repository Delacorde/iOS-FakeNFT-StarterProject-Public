import UIKit

protocol ProfileViewProtocol: AnyObject{
    func displayProfile(_ model: ProfileViewModel)
    func showError(_ message: String)
}
protocol ProfilePresenterProtocol: AnyObject{
    func viewDidLoad()
}
