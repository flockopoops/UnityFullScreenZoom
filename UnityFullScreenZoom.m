#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <substrate.h>

static void (*OriginalViewDidLayoutSubviews)(id, SEL);

static UIView *FindUnityView(UIView *view) {
    if (view == nil) return nil;

    NSString *className = NSStringFromClass(view.class);
    if ([className isEqualToString:@"UnityView"] ||
        [className hasPrefix:@"UnityView"]) {
        return view;
    }

    for (UIView *child in view.subviews) {
        UIView *result = FindUnityView(child);
        if (result != nil) return result;
    }

    return nil;
}

static void ApplyFullScreenZoom(UIViewController *controller) {
    if (controller == nil) return;

    UIView *rootView = controller.view;
    if (rootView == nil) return;

    UIView *unityView = FindUnityView(rootView);
    if (unityView == nil) unityView = rootView;

    // Utilise le système de coordonnées de la vue parente, sans toucher
    // à la vitesse, à la physique ou aux paramètres de la carte.
    CGRect parentBounds = rootView.bounds;
    CGFloat zoom = 1.08f;

    unityView.transform = CGAffineTransformIdentity;
    unityView.bounds = parentBounds;
    unityView.center = CGPointMake(CGRectGetMidX(parentBounds),
                                   CGRectGetMidY(parentBounds));
    unityView.transform = CGAffineTransformMakeScale(zoom, zoom);
    unityView.clipsToBounds = NO;
}

static void HookedViewDidLayoutSubviews(id self, SEL selector) {
    if (OriginalViewDidLayoutSubviews != NULL) {
        OriginalViewDidLayoutSubviews(self, selector);
    }

    ApplyFullScreenZoom((UIViewController *)self);
}

__attribute__((constructor))
static void UnityFullScreenZoomInit(void) {
    Class controllerClass = objc_getClass("UnityViewControllerBase");
    if (controllerClass == Nil) return;

    MSHookMessageEx(controllerClass,
                    @selector(viewDidLayoutSubviews),
                    (IMP)HookedViewDidLayoutSubviews,
                    (IMP *)&OriginalViewDidLayoutSubviews);
}
