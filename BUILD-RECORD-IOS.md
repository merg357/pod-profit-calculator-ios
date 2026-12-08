# pod-profit-calculator-ios — iOS Build Record

Stage: BUILDING (advanced from NOT STARTED on 2026-12-08, ios-port-push-daily).

## 2026-12-08
- Capacitor 7 + SPM project scaffolded — www/ = shipped Android v1.2 core (vc3; app-src/index.html verified byte-identical to the asset inside the signed v1.2 APK, SHA-256 0c0c153c…). iOS cuts: promo-code entry REMOVED in BOTH surfaces (More-sheet block + Pro-sheet card + the whole promo JS section — salt/hashes/sha256/guard/redeemPromo — with promoPro pinned false in refreshPro, the renderProState promo branch and its removed-element display lines cut, and both wiring listeners cut), store wording → App Store (all 11 billing strings; zero "Google Play" mentions remain). JS syntax-verified (`node --check`).
- Native bridge: PodBridgePlugin.swift + StoreKitManager.swift — BillingBridge {getState, refresh, buy, restore} via StoreKit `pro_unlock`; AndroidBridge {getInstallInfo (first-launch time injected at document start — every iOS install postdates the 2026-12-06 flip cutoff, so the paid-era grandfather leg never triggers), setSubScreen (state-only, mirrors Medic)}. The core uses no share/print/export surfaces, so none were bridged.
- Deployment target iOS 15.0, version 1.2 (3). Real icon (Play icon-512) + 2 hue-variant alternates + splash (Capno Assets layout).
- Bundle ID com.mergifystudios.podprofitcalc (QAA3S4ZT66). Profile "POD Profit Calculator App Store" 6d0f86dc-7485-47d0-82c3-dd664b9fbe5d (ACTIVE).
- GitHub repo merg357/pod-profit-calculator-ios created + pushed; 7 CI secrets set; compile-proof SUCCESS (48072217613, ARCHIVE SUCCEEDED verified in the run log + ci-results branch).
- Pricing: FREE + $0.99 pro_unlock IAP (Play parity — flip EXECUTED 2026-12-04). Listing pack prepared at appstore/listing.md from the Play listing record with the FILING-NOTE-1.2 pricing corrections applied. Next: ASC app record → IAP product → signed build → TestFlight → listing pack → submit.
