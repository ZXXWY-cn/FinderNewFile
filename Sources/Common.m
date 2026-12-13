#import "Common.h"
#import "BuildConfig.h"

static NSString *const WPSApplicationIDs =
    @"com.kingsoft.wpsoffice.mac,com.kingsoft.wpsoffice.mac.global,com.kingsoft.wpsoffice";

const FileType FileTypes[] = {
    {@"docx",    @"docx", @"新建 Word 文档",         @"com.microsoft.Word",       NO},
    {@"pptx",    @"pptx", @"新建 PowerPoint 演示文稿", @"com.microsoft.Powerpoint", NO},
    {@"xlsx",    @"xlsx", @"新建 Excel 工作簿",       @"com.microsoft.Excel",      NO},
    {@"txt",     @"txt",  @"新建 TXT 文本",          @"com.apple.TextEdit",       NO},
    {@"csv",     @"csv",  @"新建 CSV 表格",          nil,                         NO},
    {@"py",      @"py",   @"新建 Python 脚本",       @"org.python.IDLE",          NO},
    {@"html",    @"html", @"新建 HTML 网页",         @"com.apple.Safari",         NO},
    {@"wpsdocx", @"docx", @"新建 WPS 文字文档",      WPSApplicationIDs,           YES},
    {@"wpspptx", @"pptx", @"新建 WPS 演示文稿",      WPSApplicationIDs,           YES},
    {@"wpsxlsx", @"xlsx", @"新建 WPS 表格",          WPSApplicationIDs,           YES}
};
const NSUInteger FileTypeCount = sizeof(FileTypes) / sizeof(FileTypes[0]);

NSURL *RequestForDirectory(NSURL *directory, NSUInteger index) {
    if (!directory.isFileURL || index >= FileTypeCount) return nil;
    NSURLComponents *url = [NSURLComponents new];
    url.scheme = RequestScheme;
    url.host = RequestID;
    url.path = directory.path;
    url.query = FileTypes[index].key;
    return url.URL;
}

const FileType *TypeForRequest(NSURL *request) {
    if (![request.scheme isEqualToString:RequestScheme] ||
        ![request.host isEqualToString:RequestID] ||
        request.user || request.password || request.port || request.fragment ||
        ![request.path hasPrefix:@"/"]) return NULL;

    for (NSUInteger i = 0; i < FileTypeCount; i++) {
        if ([request.query isEqualToString:FileTypes[i].key]) return &FileTypes[i];
    }
    return NULL;
}

NSURL *CreateDocument(NSURL *request, NSURL *resources, NSError **error) {
    const FileType *type = TypeForRequest(request);
    if (!type) {
        if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain
            code:NSFileWriteInvalidFileNameError userInfo:nil];
        return nil;
    }
    NSURL *directory = [NSURL fileURLWithPath:request.path isDirectory:YES];
    NSURL *source = [[resources URLByAppendingPathComponent:@"Blank"]
                     URLByAppendingPathExtension:type->extension];
    NSData *data = [NSData dataWithContentsOfURL:source options:0 error:error];
    if (!data) return nil;

    // Use exclusive creation even if another process races this request.
    NSError *failure = nil;
    for (NSUInteger n = 1; n <= 9999; n++) {
        NSString *name = n == 1 ? type->title :
            [NSString stringWithFormat:@"%@ %lu", type->title, (unsigned long)n];
        NSURL *file = [[directory URLByAppendingPathComponent:name]
                       URLByAppendingPathExtension:type->extension];
        if ([data writeToURL:file options:NSDataWritingWithoutOverwriting error:&failure])
            return file;
        if (![failure.domain isEqualToString:NSCocoaErrorDomain] ||
            failure.code != NSFileWriteFileExistsError) break;
    }
    if (error) *error = failure;
    return nil;
}
