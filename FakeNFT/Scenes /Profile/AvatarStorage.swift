import UIKit

enum AvatarStorage {

    private static let fileName = "profile-avatar.jpg"
    private static let deletedKey = "profileAvatarDeleted"

    private static var fileURL: URL {
        FileManager.default
            .urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0]
            .appendingPathComponent(fileName)
    }

    static func save(_ image: UIImage) throws {
        guard let data = image.jpegData(
            compressionQuality: 0.85
        ) else {
            throw AvatarStorageError.encodingFailed
        }

        try data.write(
            to: fileURL,
            options: .atomic
        )

        UserDefaults.standard.set(
            false,
            forKey: deletedKey
        )
    }

    static func load() -> UIImage? {
        guard !isDeleted else {
            return nil
        }

        return UIImage(contentsOfFile: fileURL.path)
    }

    static var isDeleted: Bool {
        UserDefaults.standard.bool(forKey: deletedKey)
    }

    static func delete() {
        try? FileManager.default.removeItem(at: fileURL)

        UserDefaults.standard.set(
            true,
            forKey: deletedKey
        )
    }
}

enum AvatarStorageError: LocalizedError {
    case encodingFailed

    var errorDescription: String? {
        "Не удалось обработать фотографию"
    }
}
