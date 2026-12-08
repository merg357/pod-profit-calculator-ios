import UIKit
import Capacitor

/// Bridge view controller for POD Profit Calculator. Registers the app-local
/// PodBridgePlugin plugin before the page loads.
class ViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(PodBridgePlugin())
    }
}
