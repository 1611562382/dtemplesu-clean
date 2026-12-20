#import "DAIHostRowIcon.h"

static NSString * const kDAIRowPrefix = @"com.dtemple.su.";

NSString *DAIRowIdentifier(NSString *suffix) {
    return [kDAIRowPrefix stringByAppendingString:suffix ?: @"row"];
}

void DAIInstallHostRowIconHook(void) {
}
