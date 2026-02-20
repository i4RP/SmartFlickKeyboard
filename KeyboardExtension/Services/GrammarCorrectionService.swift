import Foundation

final class GrammarCorrectionService {

    private let session: URLSession
    private let languageToolURL = "https://api.languagetool.org/v2/check"

    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 5
        config.timeoutIntervalForResource = 10
        session = URLSession(configuration: config)
    }

    func correct(text: String, completion: @escaping (Result<CorrectionResult, Error>) -> Void) {
        let localResult = applyLocalCorrections(text: text)

        requestLanguageToolCorrection(text: localResult) { result in
            switch result {
            case .success(let apiCorrected):
                completion(.success(CorrectionResult(
                    originalText: text,
                    correctedText: apiCorrected
                )))
            case .failure:
                completion(.success(CorrectionResult(
                    originalText: text,
                    correctedText: localResult
                )))
            }
        }
    }

    private func applyLocalCorrections(text: String) -> String {
        var corrected = text

        let informalReplacements: [(String, String)] = [
            ("\\bcause\\b", "because"),
            ("\\bgonna\\b", "going to"),
            ("\\bwanna\\b", "want to"),
            ("\\bgotta\\b", "got to"),
            ("\\bkinda\\b", "kind of"),
            ("\\bsorta\\b", "sort of"),
            ("\\bdunno\\b", "don't know"),
            ("\\blemme\\b", "let me"),
            ("\\bgimme\\b", "give me"),
            ("\\btho\\b", "though"),
            ("\\bthru\\b", "through"),
            ("\\bu\\b", "you"),
            ("\\br\\b", "are"),
            ("\\bur\\b", "your"),
            ("\\bpls\\b", "please"),
            ("\\bplz\\b", "please"),
            ("\\btxt\\b", "text"),
            ("\\bmsg\\b", "message"),
            ("\\bbtw\\b", "by the way"),
            ("\\bidk\\b", "I don't know"),
            ("\\bimo\\b", "in my opinion"),
            ("\\bimho\\b", "in my humble opinion"),
        ]

        for (pattern, replacement) in informalReplacements {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                let range = NSRange(corrected.startIndex..., in: corrected)
                corrected = regex.stringByReplacingMatches(in: corrected, options: [], range: range, withTemplate: replacement)
            }
        }

        return corrected
    }

    private func requestLanguageToolCorrection(text: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard var components = URLComponents(string: languageToolURL) else {
            completion(.failure(CorrectionError.invalidURL))
            return
        }
        _ = components

        var request = URLRequest(url: URL(string: languageToolURL)!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let params = [
            "text": text,
            "language": "en-US",
            "enabledOnly": "false"
        ]
        let bodyString = params.map { key, value in
            let escapedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
            let escapedValue = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value
            return "\(escapedKey)=\(escapedValue)"
        }.joined(separator: "&")
        request.httpBody = bodyString.data(using: .utf8)

        let task = session.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(CorrectionError.noData))
                return
            }

            do {
                let result = try self.parseLanguageToolResponse(data: data, originalText: text)
                completion(.success(result))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }

    private func parseLanguageToolResponse(data: Data, originalText: String) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let matches = json["matches"] as? [[String: Any]] else {
            throw CorrectionError.invalidResponse
        }

        guard !matches.isEmpty else {
            return originalText
        }

        var corrected = originalText
        let sortedMatches = matches.sorted { m1, m2 in
            let offset1 = m1["offset"] as? Int ?? 0
            let offset2 = m2["offset"] as? Int ?? 0
            return offset1 > offset2
        }

        for match in sortedMatches {
            guard let offset = match["offset"] as? Int,
                  let length = match["length"] as? Int,
                  let replacements = match["replacements"] as? [[String: Any]],
                  let firstReplacement = replacements.first,
                  let replacementValue = firstReplacement["value"] as? String else {
                continue
            }

            let startIndex = corrected.index(corrected.startIndex, offsetBy: offset, limitedBy: corrected.endIndex)
            let endIndex = startIndex.flatMap { corrected.index($0, offsetBy: length, limitedBy: corrected.endIndex) }

            if let start = startIndex, let end = endIndex {
                corrected.replaceSubrange(start..<end, with: replacementValue)
            }
        }

        return corrected
    }
}

enum CorrectionError: Error {
    case invalidURL
    case noData
    case invalidResponse
}
