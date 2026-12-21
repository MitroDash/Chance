import AppKit
import SwiftUI

@main
struct RenderWidgetArtwork {
    @MainActor static func main() throws {
        let fm = FileManager.default
        let catalog = URL(fileURLWithPath: "Widgets/Artwork.xcassets")
        try fm.createDirectory(at: catalog, withIntermediateDirectories: true)
        let info = """
        {"info":{"author":"xcode","version":1}}
        """
        try Data(info.utf8).write(to: catalog.appendingPathComponent("Contents.json"))
        let modes = Set(CommandLine.arguments.dropFirst())
        guard modes.isSubset(of: Set(RollMode.allCases.map(\.rawValue))) else {
            throw CocoaError(.validationMissingMandatoryProperty)
        }
        for language in ChanceLanguage.allCases {
            for mode in RollMode.allCases where (modes.isEmpty || modes.contains(mode.rawValue)) && (language == .ru || mode != .die) {
                for index in [nil] + mode.outcomes.indices.map(Optional.some) {
                    let angle = mode == .roulette && index == 1 ? 315.0 : 0.0
                    try write(RollArt(mode: mode, index: index, wheelAngle: angle,
                                      widgetNeutral: index == nil, language: language),
                              mode.widgetArtworkName(index: index, language: language), in: catalog)
                }
            }
            guard modes.isEmpty || modes.contains(RollMode.roulette.rawValue) else { continue }
            for layer in WheelLayer.allCases where layer != .all && (language == .ru || layer == .rotor) {
                let suffix = language == .en ? "-en" : ""
                try write(RollArt(mode: .roulette, index: nil, wheelLayer: layer, language: language),
                          "wheel-\(layer.rawValue)\(suffix)", in: catalog)
            }
        }
    }

    @MainActor private static func write(_ art: RollArt, _ name: String, in catalog: URL) throws {
        let folder = catalog.appendingPathComponent("\(name).imageset")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let renderer = ImageRenderer(content: art.frame(width: 120, height: 120))
        renderer.scale = 3
        renderer.isOpaque = false
        guard let image = renderer.cgImage,
              let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
        else { throw CocoaError(.fileWriteUnknown) }
        try png.write(to: folder.appendingPathComponent("Art.png"))
        let contents = """
        {"images":[{"filename":"Art.png","idiom":"universal","scale":"3x"}],
         "info":{"author":"xcode","version":1}}
        """
        try Data(contents.utf8).write(to: folder.appendingPathComponent("Contents.json"))
    }
}
