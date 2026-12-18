extension Error {
    var userMessage: String{
        switch self as? NetworkClientError {
        case .httpStatusCode(let code): return "Ошибка сервера (\(code))"
        case .urlRequestError(let error): return error.localizedDescription
        case .urlSessionError: return "Нет подключения к интернету"
        default: return "Не удалось загрузить данные"
        }
    }
}
