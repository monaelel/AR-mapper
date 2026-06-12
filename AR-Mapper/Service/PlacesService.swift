import Foundation
import CoreLocation

struct PlaceSimple: Codable {
    let place_id: String
    let name: String
    let geometry: Geometry
    let photos: [Photo]?

    struct Geometry: Codable {
        let location: Location
        struct Location: Codable {
            let lat: Double
            let lng: Double
        }
    }

    struct Photo: Codable {
        let photo_reference: String
        let width: Int?
        let height: Int?
    }
}

enum PlacesError: Error {
    case missingAPIKey
    case network(Error)
    case decoding(Error)
}

class PlacesService {
    static let shared = PlacesService()
    private init() {}

    private var apiKey: String? {
        if let key = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_PLACES_API_KEY") as? String, !key.isEmpty {
            return key
        }
        return nil
    }

// unused
    func nearbyPlaces(location: CLLocationCoordinate2D, radius: Int = 200, completion: @escaping (Result<[PlaceSimple], PlacesError>) -> Void) {
        guard let key = apiKey else { completion(.failure(.missingAPIKey)); return }

        let urlString = "https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=\(location.latitude),\(location.longitude)&radius=\(radius)&key=\(key)"

        guard let url = URL(string: urlString) else { completion(.success([])); return }

        let task = URLSession.shared.dataTask(with: url) { data, resp, err in
            if let err = err { completion(.failure(.network(err))); return }
            guard let data = data else { completion(.success([])); return }
            do {
                let root = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                if let status = root?["status"] as? String, status != "OK" && status != "ZERO_RESULTS" {
                    completion(.success([])); return
                }

                let decoder = JSONDecoder()
                let wrapper = try decoder.decode(PlacesWrapper.self, from: data)
                completion(.success(wrapper.results))
            } catch {
                completion(.failure(.decoding(error)))
            }
        }

        task.resume()
    }

    func photoURL(from photoReference: String, maxWidth: Int = 400) -> URL? {
        guard let key = apiKey else { return nil }
        var comps = URLComponents(string: "https://maps.googleapis.com/maps/api/place/photo")
        comps?.queryItems = [
            URLQueryItem(name: "maxwidth", value: "\(maxWidth)"),
            URLQueryItem(name: "photoreference", value: photoReference),
            URLQueryItem(name: "key", value: key)
        ]
        return comps?.url
    }

    func downloadImage(from url: URL, completion: @escaping (Data?) -> Void) {
        let task = URLSession.shared.dataTask(with: url) { data, _, _ in
            completion(data)
        }
        task.resume()
    }
}

// Helper wrapper for decoding
private struct PlacesWrapper: Codable {
    let results: [PlaceSimple]
}
