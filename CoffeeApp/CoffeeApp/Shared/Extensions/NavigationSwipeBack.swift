import SwiftUI
import UIKit

// When we hide the system back button (to draw our own round one),
// iOS also turns off the swipe-from-the-left-edge gesture.
// This switches the gesture back on.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    open override func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return viewControllers.count > 1
    }
}
