#import <Foundation/Foundation.h>

// The extension and host share the same ordered list of templates.
typedef struct {
    NSString *extension;
    NSString *title;
    NSString *applicationID;
} FileType;

extern const FileType FileTypes[];
extern const NSUInteger FileTypeCount;

NSURL *RequestForDirectory(NSURL *directory, NSUInteger index);
const FileType *TypeForRequest(NSURL *request);
NSURL *CreateDocument(NSURL *request, NSURL *resources, NSError **error);
