import Foundation
import UIKit
import WebKit
import Capacitor

/// PodBridgePlugin — iOS counterpart of the Android shell's native surface for
/// POD Profit Calculator: `BillingBridge` (Play Billing) + `AndroidBridge`
/// shell services. A document-start user script defines both objects with the
/// exact JS-facing names/signatures the shipped web core already calls;
/// StoreKit 2 (product pro_unlock, $0.99 non-consumable) backs billing, and
/// state is pushed through `window.__onBilling` as a JSON string in the
/// Android shape: {"owned": <bool>, "status": ..., "price": "...", "debug": "..."}.
/// The core's promo-code entry is cut from the iOS copy (Jim's 2026-12-02
/// ruling: promo-code entry never ships on iOS), so the promo grant path
/// has no writer on this platform. `getInstallInfo` reports this install's
/// first-launch time — every iOS install is a fresh install (after the
/// 2026-12-06 flip cutoff), so the Android paid-era grandfather leg can
/// never trigger here.
@objc(PodBridgePlugin)
public class PodBridgePlugin: CAPPlugin, CAPBridgedPlugin {

    public let identifier = "PodBridgePlugin"
    public let jsName = "PodBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "billingBuy", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "billingRestore", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "billingRefresh", returnType: CAPPluginReturnPromise)
    ]

    private static let shimJS = #"""
(function(){
  if (window.BillingBridge) return;
  function plugin(){ return window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.PodBridge; }
  function callNative(name, opts){ var p = plugin(); if (p && p[name]) { try { var r = p[name](opts || {}); if (r && r.catch) r.catch(function(){}); } catch(e){} } }
  window.__prBillingState = '';
  window.BillingBridge = {
    getState: function(){ callNative('billingRefresh', {}); return window.__prBillingState || ''; },
    refresh: function(){ callNative('billingRefresh', {}); },
    buy: function(){ callNative('billingBuy', {}); },
    restore: function(){ callNative('billingRestore', {}); }
  };
  window.AndroidBridge = {
    getInstallInfo: function(){ return window.__podInstallInfo || '{"firstInstallTime":0,"lastUpdateTime":0}'; },
    setSubScreen: function(sub){ window.__prSubScreen = sub; }
  };
})();
"""#

    private let store = StoreKitManager()

    override public func load() {
        if let webView = bridge?.webView {
            let ucs = webView.configuration.userContentController
            ucs.addUserScript(WKUserScript(source: PodBridgePlugin.shimJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
            let defaults = UserDefaults.standard
            if defaults.object(forKey: "fiTime") == nil {
                defaults.set(Date().timeIntervalSince1970 * 1000.0, forKey: "fiTime")
            }
            let fi = Int64(defaults.double(forKey: "fiTime"))
            ucs.addUserScript(WKUserScript(source: "window.__podInstallInfo = '{\"firstInstallTime\":\(fi),\"lastUpdateTime\":\(fi)}';", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        store.onState = { [weak self] json in self?.pushBilling(json) }
        store.onToast = { [weak self] msg in self?.toast(msg) }
        store.refresh()
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        for delay in [2.0, 5.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self else { return }
                self.pushBilling(self.store.stateJSON())
            }
        }
    }

    @objc private func appDidBecomeActive() {
        store.refresh()
        eval("window.__onNativeResume&&window.__onNativeResume()")
    }

    private func eval(_ js: String) {
        DispatchQueue.main.async { [weak self] in
            self?.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    private func jsStringLiteral(_ s: String) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: [s]),
              let arr = String(data: data, encoding: .utf8),
              arr.count >= 2 else { return "\"\"" }
        return String(arr.dropFirst().dropLast())
    }

    private func pushBilling(_ json: String) {
        eval("window.__prBillingState=\(jsStringLiteral(json));window.__onBilling&&window.__onBilling(\(jsStringLiteral(json)))")
    }

    private func toast(_ msg: String) {
        eval("window.toast&&window.toast(\(jsStringLiteral(msg)))")
    }

    @objc func billingBuy(_ call: CAPPluginCall) { store.buy(); call.resolve() }
    @objc func billingRestore(_ call: CAPPluginCall) { store.restore(); call.resolve() }
    @objc func billingRefresh(_ call: CAPPluginCall) { store.refresh(); call.resolve() }
}
