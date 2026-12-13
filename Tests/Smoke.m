#import "Common.h"
#include <stdlib.h>

#define CHECK(value) do { if (!(value)) { \
    fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #value); exit(1); \
} } while (0)

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        CHECK(argc == 3);
        NSURL *resources = [NSURL fileURLWithPath:@(argv[1]) isDirectory:YES];
        NSURL *folder = [[NSURL fileURLWithPath:@(argv[2]) isDirectory:YES]
                         URLByAppendingPathComponent:@"中文 & 空格 #100% ?"];
        CHECK([NSFileManager.defaultManager createDirectoryAtURL:folder
            withIntermediateDirectories:NO attributes:nil error:NULL]);
        CHECK(FileTypeCount >= 10);
        NSMutableSet<NSString *> *seenKeys = [NSMutableSet set];
        NSUInteger optionalCount = 0;
        for (NSUInteger i = 0; i < FileTypeCount; i++) {
            CHECK(FileTypes[i].key.length > 0 && ![seenKeys containsObject:FileTypes[i].key]);
            [seenKeys addObject:FileTypes[i].key];
            if (FileTypes[i].requiresApp) optionalCount++;
            NSURL *request = RequestForDirectory(folder, i);
            CHECK(TypeForRequest(request) == &FileTypes[i]);
            CHECK([request.path isEqualToString:folder.path]);
            NSURL *file = CreateDocument(request, resources, NULL);
            CHECK(file && [file.pathExtension isEqualToString:FileTypes[i].extension]);
            NSURL *source = [[resources URLByAppendingPathComponent:@"Blank"]
                             URLByAppendingPathExtension:FileTypes[i].extension];
            CHECK([[NSData dataWithContentsOfURL:file] isEqual:[NSData dataWithContentsOfURL:source]]);
            NSData *marker = [@"已编辑" dataUsingEncoding:NSUTF8StringEncoding];
            CHECK([marker writeToURL:file atomically:YES]);
            NSURL *copy = CreateDocument(request, resources, NULL);
            CHECK([copy.URLByDeletingPathExtension.lastPathComponent hasSuffix:@" 2"]);
            CHECK([[NSData dataWithContentsOfURL:file] isEqual:marker]);
        }
        CHECK(optionalCount == 3);
        NSURLComponents *bad = [NSURLComponents componentsWithURL:RequestForDirectory(folder, 0)
                                          resolvingAgainstBaseURL:NO];
        bad.query = @"unknown";
        CHECK(!CreateDocument(bad.URL, resources, NULL));
        bad.query = @"txt";
        bad.host = @"invalid";
        CHECK(!CreateDocument(bad.URL, resources, NULL));
        CHECK(!RequestForDirectory(folder, FileTypeCount));
        CHECK(!CreateDocument(RequestForDirectory(folder, 0), folder, NULL));
        printf("PASS: %lu templates, URL validation, duplicate names, missing template\n",
               (unsigned long)FileTypeCount);
    }
    return 0;
}
