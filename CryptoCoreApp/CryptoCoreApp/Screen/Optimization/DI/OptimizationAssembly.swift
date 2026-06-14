
import UIKit
import SwiftUI

enum OptimizationAssembly {
    static func make() -> UIViewController {
        UIHostingController(rootView: OptimizationCurrenciesListView())
    }
}
