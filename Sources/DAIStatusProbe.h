#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

BOOL DTCheckAccountActive(void);   ///< 当前是否已登录抖音账号（读到 userID 才算）
BOOL DTCheckGrouponActive(void);   ///< 团购能力是否在当前客户端可用
BOOL DTCheckPayActive(void);       ///< 支付能力是否在当前客户端可用

NSString *_Nullable DTCheckAccountIdentifier(void);

NSString *_Nullable DTCheckGrouponClass(void);
NSString *_Nullable DTCheckPayClass(void);

NS_ASSUME_NONNULL_END
