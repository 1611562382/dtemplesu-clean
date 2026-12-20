#import "DAIStatusProbe.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <string.h>

static id DTKV(id obj, NSString *key) {
    if (!obj || !key) return nil;
    @try { return [obj valueForKey:key]; } @catch (NSException *e) { return nil; }
}

static NSString *DTStr(id v) {
    if ([v isKindOfClass:[NSString class]]) return v;
    if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v stringValue];
    return nil;
}

static id DTCurrentLoginUser(void) {
    NSArray<NSString *> *clsNames = @[@"AWEUserService", @"DYUserServiceImp", @"AWEAccountManager", @"IESLiveUserServiceImpl"];
    NSArray<NSString *> *singletonSels = @[@"sharedService", @"sharedInstance", @"defaultService", @"sharedManager", @"defaultManager"];
    NSArray<NSString *> *userSels = @[@"currentLoginUser", @"currentUser", @"user"];
    for (NSString *cn in clsNames) {
        Class cls = NSClassFromString(cn);
        if (!cls) continue;
        for (NSString *ss in singletonSels) {
            SEL s = NSSelectorFromString(ss);
            if (![cls respondsToSelector:s]) continue;
            id inst = nil;
            @try { inst = ((id (*)(id, SEL))objc_msgSend)(cls, s); }
            @catch (NSException *e) { inst = nil; }
            if (!inst) continue;
            for (NSString *us in userSels) {
                id u = DTKV(inst, us);
                if (u && DTStr(DTKV(u, @"userID")).length > 0) return u;
            }
        }
    }
    return nil;
}

NSString *DTCheckAccountIdentifier(void) {
    static NSString *cached = nil;
    static NSTimeInterval at = 0;
    NSTimeInterval now = [NSDate date].timeIntervalSince1970;
    if (now - at < 2.0 && at > 0) return cached;
    at = now;
    id user = DTCurrentLoginUser();
    NSString *uid = user ? DTStr(DTKV(user, @"userID")) : nil;
    cached = uid.length > 0 ? uid : nil;
    return cached;
}

BOOL DTCheckAccountActive(void) {
    return DTCheckAccountIdentifier().length > 0;
}

static NSString *DTCSearchClassContaining(NSString *keyword) {
    if (keyword.length == 0) return nil;
    const char *needle = keyword.UTF8String;
    if (!needle) return nil;
    int count = objc_getClassList(NULL, 0);
    if (count <= 0) return nil;
    Class *classes = (Class *)malloc(sizeof(Class) * (size_t)count);
    if (!classes) return nil;
    NSString *hit = nil;
    count = objc_getClassList(classes, count);
    for (int i = 0; i < count; i++) {
        const char *nm = class_getName(classes[i]);
        if (nm && nm[0] && strstr(nm, needle)) {
            hit = @(nm);
            break;
        }
    }
    free(classes);
    return hit;
}

NSString *DTCheckGrouponClass(void) {
    static NSString *cached;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (NSString *kw in @[@"GrouponContainerViewController", @"GrouponTabManager", @"GrouponImpl", @"GrouponSubPageVCManager", @"Groupon"]) {
            NSString *hit = DTCSearchClassContaining(kw);
            if (hit.length > 0) { cached = hit; break; }
        }
    });
    return cached;
}

NSString *DTCheckPayClass(void) {
    static NSString *cached;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (NSString *kw in @[@"PayServiceImpl", @"PayService", @"BDUGPayManager", @"IAPService", @"WalletService"]) {
            NSString *hit = DTCSearchClassContaining(kw);
            if (hit.length > 0) { cached = hit; break; }
        }
    });
    return cached;
}

BOOL DTCheckGrouponActive(void) {
    return DTCheckGrouponClass() != nil && DTCheckAccountActive();
}

BOOL DTCheckPayActive(void) {
    return DTCheckPayClass() != nil && DTCheckAccountActive();
}
