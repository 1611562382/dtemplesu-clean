#import <UIKit/UIKit.h>
#import "DAIConfig.h"
#import "DAISettingsInjector.h"
#import "DAILoginPay.h"

static BOOL DTSSupportedHost(void) {
    NSString *bid = [NSBundle mainBundle].bundleIdentifier ?: @"";
    return [bid hasPrefix:@"com.ss.iphone.ugc.Aweme"];
}

extern void DAIEnvPrepare(void);

static void DAIWaitThenEnvPrepare(int attempt) {
    if (attempt > 240) return;   // 最多等 60s
    UIApplication *app = [UIApplication sharedApplication];
    for (UIWindow *w in app.windows) {
        if (w.isKeyWindow && w.rootViewController) {
            @try { DAIEnvPrepare(); } @catch (__unused NSException *e) {}
            return;
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        DAIWaitThenEnvPrepare(attempt + 1);
    });
}

static void DAIWaitThenInstallSettings(int attempt) {
    if (attempt > 240) return;
    UIApplication *app = [UIApplication sharedApplication];
    for (UIWindow *w in app.windows) {
        if (w.isKeyWindow && w.rootViewController) {
            @try { [DAISettingsInjector install]; } @catch (__unused NSException *e) {}
            return;
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        DAIWaitThenInstallSettings(attempt + 1);
    });
}

#ifdef DAI_DEFER_BOOT
static void DAIWaitAndBoot(int attempt) {
    if (attempt > 240) return;
    UIApplication *app = [UIApplication sharedApplication];
    for (UIWindow *w in app.windows) {
        if (w.isKeyWindow && w.rootViewController) {
            @try { DAISessionStart(); } @catch (__unused NSException *e) {}
#ifndef TS_LITE
            @try { [DAISettingsInjector install]; } @catch (__unused NSException *e) {}
#endif
            return;
        }
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        DAIWaitAndBoot(attempt + 1);
    });
}
#endif

__attribute__((constructor))
static void DAIInit(void) {
    @autoreleasepool {
        if (!DTSSupportedHost()) return;
#ifdef DAI_DEFER_BOOT
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            DAIWaitAndBoot(0);
        });
#else
        @try { DAISessionStart(); } @catch (__unused NSException *e) {}
#ifndef TS_LITE
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            DAIWaitThenInstallSettings(0);
        });
#endif
#endif
        if (DAIPassGrouponEnabled()) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                DAIWaitThenEnvPrepare(0);
            });
        }
    }
}
