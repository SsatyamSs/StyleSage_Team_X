
//  ClothingAIAnalyser.swift
//  StyleTabAppTeamX
//
//  Created by Udit Singh Bisht on 13/04/26.
//
import UIKit
 
// MARK: - Result Model
 
struct ClothingAnalysis {
    var category:    String   // e.g. "Upper"
    var subcategory: String   // e.g. "T-Shirts"
    var colour:      String   // e.g. "White"
    var occasion:    String   // e.g. "Casual"
    var season:      String   // e.g. "Summer"
    var fabric:      String   // e.g. "Cotton"
    var brand:       String   // e.g. "Zara" or ""
    var fit:         String   // e.g. "Regular"
}
 
// MARK: - Analyser
 
class ClothingAIAnalyser {
 
    static let shared = ClothingAIAnalyser()
    private init() {}
 
    private let fallbackAPIKey = "AIzaSyD-Nr2WhV6U2XdoflNwbkQU6RkzCn8zdqE"
 
    // ✅ RETRY CONFIG
    private let maxRetries = 3
    private let retryDelay: TimeInterval = 2.0
 
    private var apiKey: String {
        let envKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"]?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let infoPlistKey = (Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
 
        if let envKey, !envKey.isEmpty { return envKey }
        if let infoPlistKey, !infoPlistKey.isEmpty { return infoPlistKey }
        return fallbackAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
    }
 
    // ✅ PUBLIC: Entry point — automatically retries up to 3 times
    func analyse(image: UIImage,
                 completion: @escaping (Result<ClothingAnalysis, Error>) -> Void) {
        attemptAnalyse(image: image, retriesLeft: maxRetries, completion: completion)
    }
 
    // ✅ PRIVATE: Recursive retry function
    private func attemptAnalyse(image: UIImage,
                                retriesLeft: Int,
                                completion: @escaping (Result<ClothingAnalysis, Error>) -> Void) {
 
        let apiKey = apiKey
        guard !apiKey.isEmpty else {
            completion(.failure(makeError("Missing Gemini API key. Add `GEMINI_API_KEY` to Info.plist or your environment.")))
            return
        }
 
        // 1. Compress image to base64
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            completion(.failure(makeError("Could not compress image")))
            return
        }
        let base64Image = imageData.base64EncodedString()
 
        // 2. Build Gemini API URL
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
        guard let url = URL(string: urlString) else {
            completion(.failure(makeError("Invalid URL")))
            return
        }
 
        // 3. Build request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 45
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
 
        // 4. Prompt
        let prompt = """
        You are a fashion expert AI. Look at this clothing image carefully and return ONLY a valid JSON object. No explanation, no markdown, no backticks — just raw JSON.
        
        Use exactly these keys and allowed values:
        
        {
          "category": one of exactly ["Upper", "Bottoms", "Dresses", "Outerwear", "Accessories", "Shoes"],
          "subcategory": most specific type, e.g. "T-Shirts", "Jeans", "Sneakers", "Blazer", "Handbag",
          "colour": main colour name in English e.g. "White", "Navy Blue", "Olive Green",
          "occasion": one of exactly ["Casual", "Formal", "Party", "Work", "Sport", "Beach", "Evening"],
          "season": one of exactly ["Summer", "Winter", "All Season"],
          "fabric": most likely from ["Cotton", "Denim", "Silk", "Wool", "Leather", "Linen", "Velvet", "Polyester", "Synthetic"],
          "brand": brand name if visible on clothing, otherwise empty string "",
          "fit": one of exactly ["Regular", "Slim Fit", "Skinny Fit", "Oversized", "Relaxed"]
        }
        """
 
        // 5. Build body
        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt],
                        [
                            "inlineData": [
                                "mimeType": "image/jpeg",
                                "data": base64Image
                            ]
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.1,
                "maxOutputTokens": 300,
                "responseMimeType": "application/json"
            ]
        ]
 
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
 
        // 6. Call API
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self else { return }
 
            // ✅ RETRY on network error
            if let error = error {
                if retriesLeft > 0 {
                    print("⚠️ Network error, retrying in \(self.retryDelay)s... (\(retriesLeft) left)")
                    DispatchQueue.global().asyncAfter(deadline: .now() + self.retryDelay) {
                        self.attemptAnalyse(image: image, retriesLeft: retriesLeft - 1, completion: completion)
                    }
                } else {
                    completion(.failure(error))
                }
                return
            }
 
            guard let data = data else {
                completion(.failure(self.makeError("No data received")))
                return
            }
 
            // ✅ RETRY on rate limit (503 or 429)
            if let httpResponse = response as? HTTPURLResponse {
                let status = httpResponse.statusCode
                if (status == 429 || status == 503) && retriesLeft > 0 {
                    print("⚠️ Gemini busy (status \(status)), retrying in \(self.retryDelay)s... (\(retriesLeft) left)")
                    DispatchQueue.global().asyncAfter(deadline: .now() + self.retryDelay) {
                        self.attemptAnalyse(image: image, retriesLeft: retriesLeft - 1, completion: completion)
                    }
                    return
                }
 
                if !(200...299).contains(status) {
                    completion(.failure(self.apiError(from: data,
                                                      fallback: "Gemini request failed with status \(status)")))
                    return
                }
            }
 
            // ✅ RETRY if API returns a "high demand" error message
            if let apiError = self.extractAPIError(from: data) {
                let msg = apiError.localizedDescription.lowercased()
                if (msg.contains("high demand") || msg.contains("overloaded") || msg.contains("unavailable"))
                    && retriesLeft > 0 {
                    print("⚠️ Gemini overloaded, retrying in \(self.retryDelay)s... (\(retriesLeft) left)")
                    DispatchQueue.global().asyncAfter(deadline: .now() + self.retryDelay) {
                        self.attemptAnalyse(image: image, retriesLeft: retriesLeft - 1, completion: completion)
                    }
                    return
                }
                completion(.failure(apiError))
                return
            }
 
            // 7. Parse Gemini response
            do {
                guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let candidates = json["candidates"] as? [[String: Any]],
                      let first = candidates.first,
                      let content = first["content"] as? [String: Any],
                      let parts = content["parts"] as? [[String: Any]]
                else {
                    let rawResponse = String(data: data, encoding: .utf8) ?? ""
                    print("⚠️ Gemini raw response:", rawResponse.isEmpty ? "nil" : rawResponse)
                    completion(.success(self.inferredAnalysis(from: rawResponse, image: image)))
                    return
                }
 
                let text = parts
                    .compactMap { $0["text"] as? String }
                    .joined(separator: "\n")
 
                let clean = text
                    .replacingOccurrences(of: "```json", with: "")
                    .replacingOccurrences(of: "```", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
 
                print("✅ Gemini response:", clean)
 
                let analysis = try self.analysis(from: clean, image: image)
                completion(.success(analysis))

            } catch {
                completion(.success(self.inferredAnalysis(from: "", image: image)))
            }
        }.resume()
    }
 
    private func makeError(_ msg: String) -> Error {
        NSError(domain: "ClothingAI", code: 0,
                userInfo: [NSLocalizedDescriptionKey: msg])
    }
 
    private func extractAPIError(from data: Data) -> Error? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any] else {
            return nil
        }
 
        let message = error["message"] as? String ?? "Gemini returned an unknown error."
        return makeError(message)
    }
 
    private func apiError(from data: Data, fallback: String) -> Error {
        extractAPIError(from: data) ?? makeError(fallback)
    }
 
    private func analysis(from text: String, image: UIImage) throws -> ClothingAnalysis {
        if let result = try? parseResultDictionary(from: text) {
            return normalizedAnalysis(makeAnalysis(from: result))
        }

        if let result = parseKeyValuePairs(from: text) {
            return normalizedAnalysis(makeAnalysis(from: result))
        }

        return normalizedAnalysis(inferredAnalysis(from: text, image: image))
    }

    private func normalizedAnalysis(_ analysis: ClothingAnalysis) -> ClothingAnalysis {
        var normalized = analysis

        let rawOccasion = analysis.occasion.trimmingCharacters(in: .whitespacesAndNewlines)
        let validOccasions = ["Casual", "Formal", "Party", "Work", "Sport", "Beach", "Evening"]
        if let match = validOccasions.first(where: { $0.caseInsensitiveCompare(rawOccasion) == .orderedSame }) {
            normalized.occasion = match
        } else if rawOccasion.isEmpty {
            normalized.occasion = "Casual"
        } else {
            normalized.occasion = rawOccasion.capitalized
        }

        let rawSeason = analysis.season.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch rawSeason {
        case "winter":
            normalized.season = "Winter"
        case "summer":
            normalized.season = "Summer"
        case "spring", "fall", "autumn", "all season", "all-season", "allseason":
            normalized.season = "All Season"
        default:
            normalized.season = "All Season"
        }

        return normalized
    }
 
    private func parseResultDictionary(from text: String) throws -> [String: Any] {
        let candidates = [
            text.trimmingCharacters(in: .whitespacesAndNewlines),
            sanitizedJSONCandidate(from: text),
            extractJSONObjectString(from: text)
        ].compactMap { $0 }.filter { !$0.isEmpty }
 
        for candidate in candidates {
            guard let resultData = candidate.data(using: .utf8) else { continue }
 
            if let result = try? JSONSerialization.jsonObject(with: resultData) as? [String: Any] {
                return result
            }
 
            if let array = try? JSONSerialization.jsonObject(with: resultData) as? [[String: Any]],
               let first = array.first {
                return first
            }
        }
 
        throw makeError("Could not read AI response. The model returned text in an unexpected format.")
    }
 
    private func sanitizedJSONCandidate(from text: String) -> String? {
        let normalized = text
            .replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
 
        return normalized.isEmpty ? nil : normalized
    }
 
    private func extractJSONObjectString(from text: String) -> String? {
        guard let start = text.firstIndex(of: "{"),
              let end = text.lastIndex(of: "}") else {
            return nil
        }
 
        return String(text[start...end]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
 
    private func parseKeyValuePairs(from text: String) -> [String: Any]? {
        let normalized = text
            .replacingOccurrences(of: "•", with: "\n")
            .replacingOccurrences(of: ";", with: "\n")
            .replacingOccurrences(of: ", ", with: "\n")
 
        var result: [String: Any] = [:]
        let aliases: [String: [String]] = [
            "category": ["category", "type"],
            "subcategory": ["subcategory", "sub-category", "sub category", "item type"],
            "colour": ["colour", "color", "main color", "main colour"],
            "occasion": ["occasion", "use", "style"],
            "season": ["season"],
            "fabric": ["fabric", "material"],
            "brand": ["brand", "label"],
            "fit": ["fit"]
        ]
 
        normalized
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .forEach { line in
                let separators = [":", "-", "="]
 
                for separator in separators {
                    let parts = line.components(separatedBy: separator)
                    guard parts.count >= 2 else { continue }
 
                    let rawKey = parts[0].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                    let value = parts.dropFirst().joined(separator: separator)
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
 
                    guard !value.isEmpty else { continue }
 
                    for (canonicalKey, names) in aliases where names.contains(rawKey) {
                        result[canonicalKey] = value
                    }
                }
            }
 
        if result.isEmpty { return nil }
        return result
    }
 
    private func makeAnalysis(from result: [String: Any]) -> ClothingAnalysis {
        let rawCategory = result["category"] as? String
        let rawSubcategory = (result["subcategory"] as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let combinedCategoryInput = [rawCategory, rawSubcategory]
            .compactMap { $0 }
            .joined(separator: " ")

        return ClothingAnalysis(
            category: normalizedCategory(combinedCategoryInput),
            subcategory: normalizedSubcategory(rawSubcategory),
            colour: (result["colour"] as? String ?? result["color"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            occasion: normalizedOccasion(result["occasion"] as? String),
            season: normalizedSeason(result["season"] as? String),
            fabric: (result["fabric"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            brand: (result["brand"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            fit: normalizedFit(result["fit"] as? String)
        )
    }
 
    private func inferredAnalysis(from text: String, image: UIImage? = nil) -> ClothingAnalysis {
        let normalized = text
            .lowercased()
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")

        let imageGuess = image.flatMap { inferredImageDetails(from: $0) }
        let category = normalizedCategory(normalized).isEmpty
            ? (imageGuess?.category ?? "")
            : normalizedCategory(normalized)
        let subcategory = inferredSubcategory(from: normalized, category: category)
        let colour = inferredColour(from: normalized).isEmpty
            ? (imageGuess?.colour ?? "")
            : inferredColour(from: normalized)
        let occasion = normalizedOccasion(normalized)
        let season = normalizedSeason(normalized)
        let fabric = inferredFabric(from: normalized)
        let fit = normalizedFit(normalized)
 
        return ClothingAnalysis(
            category: category, subcategory: subcategory,
            colour: colour, occasion: occasion, season: season,
            fabric: fabric, brand: "", fit: fit
        )
    }
 
    private func inferredSubcategory(from text: String, category: String) -> String {
        let keywordMap: [(String, String)] = [
            ("t-shirt", "T-Shirts"), ("tee shirt", "T-Shirts"), ("tee", "T-Shirts"),
            ("shirt", "Shirts"), ("blouse", "Blouses"), ("sweater", "Sweaters"),
            ("hoodie", "Hoodies"), ("jeans", "Jeans"), ("jean", "Jeans"),
            ("pants", "Pants"), ("trouser", "Pants"), ("shorts", "Shorts"),
            ("skirt", "Skirts"), ("jacket", "Jackets"), ("coat", "Coats"),
            ("sneaker", "Sneakers"), ("boot", "Boots"), ("heel", "Heels"), ("dress", "Casual")
        ]
        for (keyword, value) in keywordMap where text.contains(keyword) { return value }
        switch category {
        case "Shoes": return "Sneakers"
        case "Accessories": return "Bags"
        default: return ""
        }
    }

    private func normalizedSubcategory(_ value: String) -> String {
        let raw = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = raw.lowercased()
        if lower.contains("t-shirt") || lower.contains("tee") { return "T-Shirts" }
        if lower.contains("shirt") { return "Shirts" }
        if lower.contains("blouse") { return "Blouses" }
        if lower.contains("sweater") { return "Sweaters" }
        if lower.contains("hoodie") { return "Hoodies" }
        if lower.contains("jean") { return "Jeans" }
        if lower.contains("pant") || lower.contains("trouser") { return "Pants" }
        if lower.contains("short") { return "Shorts" }
        if lower.contains("skirt") { return "Skirts" }
        if lower.contains("jacket") || lower.contains("blazer") { return "Jackets" }
        if lower.contains("coat") { return "Coats" }
        if lower.contains("sneaker") || lower.contains("trainer") { return "Sneakers" }
        if lower.contains("boot") { return "Boots" }
        if lower.contains("heel") { return "Heels" }
        if lower.contains("bag") || lower.contains("handbag") { return "Bags" }
        if lower.contains("watch") { return "Watches" }
        if lower.contains("jewel") { return "Jewelry" }
        return raw
    }
 
    private func inferredColour(from text: String) -> String {
        let colours: [(String, String)] = [
            ("black", "Black"), ("white", "White"), ("pink", "Pink"), ("red", "Red"),
            ("blue", "Blue"), ("navy", "Navy Blue"), ("green", "Green"), ("yellow", "Yellow"),
            ("orange", "Orange"), ("purple", "Purple"), ("lavender", "Lavender"),
            ("brown", "Brown"), ("beige", "Beige"), ("cream", "Cream"),
            ("grey", "Gray"), ("gray", "Gray"), ("olive", "Olive Green")
        ]
        for (keyword, value) in colours where text.contains(keyword) { return value }
        return ""
    }
 
    private func inferredFabric(from text: String) -> String {
        let fabrics: [(String, String)] = [
            ("cotton", "Cotton"), ("denim", "Denim"), ("silk", "Silk"), ("wool", "Wool"),
            ("leather", "Leather"), ("linen", "Linen"), ("velvet", "Velvet"),
            ("polyester", "Polyester"), ("synthetic", "Synthetic")
        ]
        for (keyword, value) in fabrics where text.contains(keyword) { return value }
        return ""
    }
 
    private func normalizedCategory(_ value: String?) -> String {
        let raw = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if raw.contains("top") || raw.contains("upper") || raw.contains("shirt") || raw.contains("tee") || raw.contains("blouse") { return "Upper" }
        if raw.contains("bottom") || raw.contains("pant") || raw.contains("jean") || raw.contains("trouser") || raw.contains("short") || raw.contains("skirt") { return "Bottoms" }
        if raw.contains("dress") { return "Dresses" }
        if raw.contains("outer") || raw.contains("jacket") || raw.contains("coat") || raw.contains("blazer") || raw.contains("hoodie") { return "Outerwear" }
        if raw.contains("shoe") || raw.contains("sneaker") || raw.contains("boot") || raw.contains("heel") || raw.contains("sandal") { return "Shoes" }
        if raw.contains("bag") || raw.contains("watch") || raw.contains("jewel") || raw.contains("accessor") { return "Accessories" }
        return ""
    }
 
    private func normalizedOccasion(_ value: String?) -> String {
        let raw = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if raw.contains("formal") { return "Formal" }
        if raw.contains("party") { return "Party" }
        if raw.contains("work") || raw.contains("office") { return "Work" }
        if raw.contains("sport") || raw.contains("gym") || raw.contains("athletic") { return "Sport" }
        if raw.contains("beach") || raw.contains("vacation") || raw.contains("holiday") { return "Beach" }
        if raw.contains("evening") || raw.contains("night") { return "Evening" }
        return ""
    }
 
    private func normalizedSeason(_ value: String?) -> String {
        let raw = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if raw.contains("spring") { return "Spring" }
        if raw.contains("summer") { return "Summer" }
        if raw.contains("fall") || raw.contains("autumn") { return "Fall" }
        if raw.contains("winter") { return "Winter" }
        return ""
    }
 
    private func normalizedFit(_ value: String?) -> String {
        let raw = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if raw.contains("slim") { return "Slim Fit" }
        if raw.contains("skinny") { return "Skinny Fit" }
        if raw.contains("oversized") || raw.contains("over sized") { return "Oversized" }
        if raw.contains("relaxed") || raw.contains("loose") { return "Relaxed" }
        return "Regular"
    }

    private func inferredImageDetails(from image: UIImage) -> (category: String, colour: String)? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }

        let aspect = size.width / size.height
        let category: String
        if aspect > 1.18 {
            category = "Shoes"
        } else if aspect < 0.62 {
            category = "Dresses"
        } else {
            category = ""
        }

        return (category, dominantColourName(from: image))
    }

    private func dominantColourName(from image: UIImage) -> String {
        guard let cgImage = image.cgImage else { return "" }

        let width = 24
        let height = 24
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var pixels = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return "" }

        context.interpolationQuality = .medium
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var buckets: [String: Int] = [:]
        for index in stride(from: 0, to: pixels.count, by: bytesPerPixel) {
            let r = Int(pixels[index])
            let g = Int(pixels[index + 1])
            let b = Int(pixels[index + 2])
            let a = Int(pixels[index + 3])
            guard a > 40 else { continue }

            let brightness = (r + g + b) / 3
            let saturation = max(r, max(g, b)) - min(r, min(g, b))
            guard !(brightness > 230 && saturation < 24) else { continue }

            let name = colourName(red: r, green: g, blue: b)
            buckets[name, default: 0] += max(1, saturation + abs(128 - brightness) / 2)
        }

        return buckets.max(by: { $0.value < $1.value })?.key ?? ""
    }

    private func colourName(red r: Int, green g: Int, blue b: Int) -> String {
        let maxChannel = max(r, max(g, b))
        let minChannel = min(r, min(g, b))
        let brightness = (r + g + b) / 3
        let saturation = maxChannel - minChannel

        if brightness < 42 { return "Black" }
        if brightness > 218 && saturation < 28 { return "White" }
        if saturation < 26 { return "Gray" }
        if r > 150 && g > 110 && b < 90 { return "Brown" }
        if r > g + 35 && r > b + 35 { return "Red" }
        if g > r + 25 && g > b + 20 { return "Green" }
        if b > r + 25 && b > g + 15 { return "Blue" }
        if r > 130 && b > 120 && g < 120 { return "Purple" }
        if r > 170 && g > 130 && b < 90 { return "Yellow" }
        if r > 150 && g > 80 && b < 80 { return "Orange" }
        if r > 150 && b > 120 { return "Pink" }
        return "Brown"
    }
}
