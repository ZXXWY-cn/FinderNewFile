#import "Common.h"
#import "BuildConfig.h"

const FileType FileTypes[] = {
    {@"docx", @"新建 Word 文档",         @"com.microsoft.Word"},
    {@"pptx", @"新建 PowerPoint 演示文稿", @"com.microsoft.Powerpoint"},
    {@"xlsx", @"新建 Excel 工作簿",       @"com.microsoft.Excel"},
    {@"txt",  @"新建 TXT 文本",          @"com.apple.TextEdit"},
    {@"csv",  @"新建 CSV 表格",          nil},
    {@"py",   @"新建 Python 脚本",       @"org.python.IDLE"},
    {@"html", @"新建 HTML 网页",         @"com.apple.Safari"}
};
const NSUInteger FileTypeCount = sizeof(FileTypes) / sizeof(FileTypes[0]);

NSURL *RequestForDirectory(NSURL *directory, NSUInteger index) {
    if (!directory.isFileURL || index >= FileTypeCount) return nil;
    NSURLComponents *url = [NSURLComponents new];
    url.scheme = RequestScheme;
    url.host = RequestID;
    url.path = directory.path;
    url.query = FileTypes[index].extension;
    return url.URL;
}

const FileType *TypeForRequest(NSURL *request) {
    if (![request.scheme isEqualToString:RequestScheme] ||
        ![request.host isEqualToString:RequestID] ||
        request.user || request.password || request.port || request.fragment ||
        ![request.path hasPrefix:@"/"]) return NULL;

    for (NSUInteger i = 0; i < FileTypeCount; i++) {
        if ([request.query isEqualToString:FileTypes[i].extension]) return &FileTypes[i];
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
