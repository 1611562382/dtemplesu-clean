#import <Foundation/Foundation.h>

void DAILogWriteLine(NSString *tag, NSString *msg);
NSURL *DAILogExportURL(void);        // 生成临时文件，仅在用户主动导出时调用
NSUInteger DAILogLineCount(void);

void DAILogPurgeLegacy(void);   // 清理旧版本遗留的磁盘日志（仅删除，不新建）

#define DAILogWriteLine(...) do {} while (0)
