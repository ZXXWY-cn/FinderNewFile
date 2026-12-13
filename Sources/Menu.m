#import <Cocoa/Cocoa.h>
#import <FinderSync/FinderSync.h>
#import "Common.h"

@interface FinderNewFileMenu : FIFinderSync
@end

static NSURL *ApplicationURLForIDs(NSWorkspace *workspace, NSString *applicationIDs) {
    if (!applicationIDs.length) return nil;
    for (NSString *bundleID in [applicationIDs componentsSeparatedByString:@","]) {
        if (!bundleID.length) continue;
        NSURL *app = [workspace URLForApplicationWithBundleIdentifier:bundleID];
        if (app) return app;
    }
    return nil;
}

@implementation FinderNewFileMenu
- (instancetype)init {
    self = [super init];
    if (self) {
        NSURL *root = [NSURL fileURLWithPath:@"/" isDirectory:YES];
        [FIFinderSyncController defaultController].directoryURLs = [NSSet setWithObject:root];
    }
    return self;
}

- (NSMenu *)menuForMenuKind:(FIMenuKind)kind {
    if (kind != FIMenuKindContextualMenuForContainer) return nil;
    NSMenu *menu = [NSMenu new];
    NSWorkspace *workspace = NSWorkspace.sharedWorkspace;
    BOOL addedOptionalSeparator = NO;
    for (NSUInteger i = 0; i < FileTypeCount; i++) {
        FileType type = FileTypes[i];
        NSURL *app = ApplicationURLForIDs(workspace, type.applicationID);
        if (type.requiresApp && !app) continue;
        if (type.requiresApp && !addedOptionalSeparator && menu.numberOfItems > 0) {
            [menu addItem:[NSMenuItem separatorItem]];
            addedOptionalSeparator = YES;
        }
        NSMenuItem *item = [menu addItemWithTitle:type.title
                                           action:@selector(createFile:) keyEquivalent:@""];
        item.tag = (NSInteger)i;
        item.target = self;
        NSString *path = app.path ?: [NSBundle.mainBundle pathForResource:@"Blank"
                                                                   ofType:type.extension];
        if (path) {
            NSImage *icon = [[workspace iconForFile:path] copy];
            icon.size = NSMakeSize(16, 16);
            item.image = icon;
        }
    }
    return menu;
}

- (void)createFile:(NSMenuItem *)item {
    NSURL *directory = [FIFinderSyncController defaultController].targetedURL;
    NSURL *request = RequestForDirectory(directory, (NSUInteger)item.tag);
    if (request) [NSWorkspace.sharedWorkspace openURL:request];
}
@end
