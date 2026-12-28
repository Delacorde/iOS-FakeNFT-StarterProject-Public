enum LoadingState: Equatable {
    case loading
    case success
    case error(String)
}

protocol LoadingStateView: AnyObject{
    func render(state: LoadingState)
}
