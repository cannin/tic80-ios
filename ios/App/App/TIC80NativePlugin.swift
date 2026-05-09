import Capacitor
import Foundation

extension Notification.Name {
    static let tios80OpenCart = Notification.Name("Tios80OpenCart")
}

@objc(TIC80NativePlugin)
public class TIC80NativePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "TIC80NativePlugin"
    public let jsName = "TIC80Native"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "openCart", returnType: CAPPluginReturnPromise)
    ]

    @objc func openCart(_ call: CAPPluginCall) {
        guard let filename = call.getString("filename"), filename.lowercased().hasSuffix(".tic") else {
            call.reject("Expected a .tic cartridge filename.")
            return
        }

        let cartURL = Tios80DocumentImporter.documentsFolder
            .appendingPathComponent(filename)

        guard FileManager.default.fileExists(atPath: cartURL.path) else {
            call.resolve([
                "opened": false,
                "message": "Cartridge is not in the Tios80 Documents folder."
            ])
            return
        }

        NotificationCenter.default.post(
            name: .tios80OpenCart,
            object: nil,
            userInfo: ["path": cartURL.path]
        )

        call.resolve([
            "opened": true,
            "path": cartURL.path,
            "message": "Native TIC-80 handoff sent."
        ])
    }
}
