#import <Cocoa/Cocoa.h>
#import <FinderSync/FinderSync.h>
#import "Common.h"

@interface HostDelegate : NSObject <NSApplicationDelegate>
@property(nonatomic) BOOL receivedRequest;
@end

@implementation HostDelegate
- (void)application:(NSApplication *)app openURLs:(NSArray<NSURL *> *)urls {
    self.receivedRequest = YES;
    NSMutableArray<NSURL *> *created = [NSMutableArray array];
    for (NSURL *request in urls) {
        if (!TypeForRequest(request)) continue;
        NSError *error = nil;
        NSURL *file = CreateDocument(request, NSBundle.mainBundle.resourceURL, &error);
        if (file) {
            [created addObject:file];
        } else {
            [app activateIgnoringOtherApps:YES];
            NSAlert *alert = [NSAlert new];
            alert.messageText = @"无法新建文件";
            alert.informativeText = error.localizedDescription ?: @"请检查文件夹写入权限和模板。";
            [alert runModal];
        }
    }
    if (created.count) [NSWorkspace.sharedWorkspace activateFileViewerSelectingURLs:created];
    [app terminate:nil];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    if (self.receivedRequest) return;
    [NSApp activateIgnoringOtherApps:YES];
    NSAlert *alert = [NSAlert new];
    alert.messageText = @"FinderNewFile";
    alert.informativeText = @"在桌面或访达文件夹的空白处点右键，选择要创建的文件类型。"
                            @"如果菜单没有显示，请在系统设置中启用 FinderNewFile 访达扩展。";
    [alert addButtonWithTitle:@"好"];
    [alert addButtonWithTitle:@"管理扩展"];
    if ([alert runModal] == NSAlertSecondButtonReturn)
        [FIFinderSyncController showExtensionManagementInterface];
    [NSApp terminate:nil];
}
@end

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        __attribute__((objc_precise_lifetime)) HostDelegate *delegate = [HostDelegate new];
        NSApp.delegate = delegate;
        [NSApp run];
    }
    return 0;
}
