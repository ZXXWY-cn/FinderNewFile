#import <Foundation/Foundation.h>

// The extension and host share the same ordered list of templates.
typedef struct {
    NSString *key;
    NSString *extension;
    NSString *title;
    NSString *applicationID;
    BOOL requiresApp;
} FileType;

extern const FileType FileTypes[];
extern const NSUInteger FileTypeCount;

NSURL *RequestForDirectory(NSURL *directory, NSUInteger index);
const FileType *TypeForRequest(NSURL *request);
NSURL *CreateDocument(NSURL *request, NSURL *resources, NSError **error);
