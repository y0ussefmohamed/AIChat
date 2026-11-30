import Foundation
import UIKit

struct PrexzyAIImageService: AIImageService {
    private static let endpoint = URL(string: "https://prexzyapis.com/ai/genimage")!
    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 90
        configuration.timeoutIntervalForResource = 90
        return URLSession(configuration: configuration)
    }()

    func generateImage(input: String) async throws -> UIImage {
        let prompt = "\(input), hyperrealistic, photorealistic, 8K, DSLR, sharp focus, studio lighting, highly detailed"
        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(PrexzyGenerationRequest(prompt: prompt))

        let (data, response) = try await Self.session.data(for: request)
        try validate(response)

        guard let generation = try? JSONDecoder().decode(PrexzyGenerationResponse.self, from: data),
              generation.status,
              let imageURL = generation.imageURL,
              imageURL.scheme == "https",
              imageURL.host == Self.endpoint.host else {
            throw AIError.noImageFound
        }

        let imageRequest = URLRequest(url: imageURL, timeoutInterval: 15)
        let (imageData, imageResponse) = try await Self.session.data(for: imageRequest)
        try validate(imageResponse)

        guard let image = UIImage(data: imageData) else { throw AIError.invalidImageData }
        return image
    }

    private func validate(_ response: URLResponse) throws {
        switch (response as? HTTPURLResponse)?.statusCode {
        case 200:
            return
        case 429:
            throw AIError.imageServiceBusy
        default:
            throw AIError.noImageFound
        }
    }
}

private struct PrexzyGenerationRequest: Encodable {
    let prompt: String
    let width = 1024
    let height = 1024
}

private struct PrexzyGenerationResponse: Decodable {
    let status: Bool
    let imageURL: URL?

    enum CodingKeys: String, CodingKey {
        case status
        case imageURL = "image_url"
    }
}
