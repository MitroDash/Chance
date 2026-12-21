import AppKit
import CryptoKit

@main
struct WidgetArtworkChecks {
    static func main() throws {
        let catalog = URL(fileURLWithPath: "Widgets/Artwork.xcassets")
        var checked = 0
        for language in ChanceLanguage.allCases {
            for mode in RollMode.allCases where language == .ru || mode != .die {
                var hashes = Set<SHA256.Digest>()
                for index in [nil] + mode.outcomes.indices.map(Optional.some) {
                    let asset = mode.widgetArtworkName(index: index, language: language)
                    let url = catalog.appendingPathComponent("\(asset).imageset/Art.png")
                    let data = try Data(contentsOf: url)
                    let bitmap = NSBitmapImageRep(data: data)!
                    precondition(bitmap.pixelsWide == 360 && bitmap.pixelsHigh == 360)
                    precondition(bitmap.hasAlpha)
                    for x in [0, 359] {
                        for y in [0, 359] {
                            precondition(bitmap.colorAt(x: x, y: y)?.alphaComponent == 0)
                        }
                    }
                    precondition(bitmap.colorAt(x: 180, y: 180)!.alphaComponent > 0.9)
                    if index != nil { precondition(hashes.insert(SHA256.hash(data: data)).inserted) }
                    checked += 1
                }
            }
        }
        precondition(checked == 61)
        print("61 widget images verified: dimensions, alpha and distinct outcomes.")
    }
}
