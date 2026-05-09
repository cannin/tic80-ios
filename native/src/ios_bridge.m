#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dispatch/dispatch.h>

#import "SDL.h"
#import "ios_bridge.h"

#include <limits.h>
#include <stdbool.h>
#include <string.h>

static NSString* pending_cart_path;
static char documents_path_buffer[PATH_MAX];
static char pending_cart_path_buffer[PATH_MAX];

static UIWindow* tic80_ios_active_window(void)
{
    if(@available(iOS 13.0, *))
    {
        for(UIScene* scene in UIApplication.sharedApplication.connectedScenes)
        {
            if(scene.activationState != UISceneActivationStateForegroundActive || ![scene isKindOfClass:UIWindowScene.class])
                continue;

            UIWindowScene* window_scene = (UIWindowScene*)scene;

            for(UIWindow* window in window_scene.windows)
                if(window.isKeyWindow)
                    return window;

            if(window_scene.windows.count > 0)
                return window_scene.windows.firstObject;
        }
    }

    return nil;
}

static NSString* tic80_ios_unique_destination(NSString* file_name)
{
    NSString* documents = [NSString stringWithUTF8String:tic80_ios_documents_path()];
    NSString* base_name = [file_name stringByDeletingPathExtension];
    NSString* extension = [file_name pathExtension];
    NSString* destination = [documents stringByAppendingPathComponent:file_name];
    NSFileManager* manager = [NSFileManager defaultManager];
    NSInteger suffix = 1;

    while([manager fileExistsAtPath:destination])
    {
        NSString* candidate = [NSString stringWithFormat:@"%@-%ld.%@", base_name, (long)suffix, extension];
        destination = [documents stringByAppendingPathComponent:candidate];
        suffix++;
    }

    return destination;
}

const char* tic80_ios_documents_path(void)
{
    @autoreleasepool
    {
        NSArray<NSString*>* paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString* documents = [paths firstObject];

        if(documents.length == 0)
            documents = NSTemporaryDirectory();

        [[NSFileManager defaultManager] createDirectoryAtPath:documents
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];

        NSString* normalized = [documents stringByAppendingString:@"/"];
        strncpy(documents_path_buffer, normalized.UTF8String, sizeof(documents_path_buffer) - 1);
        documents_path_buffer[sizeof(documents_path_buffer) - 1] = '\0';
        return documents_path_buffer;
    }
}

void tic80_ios_prepare_audio_session(void)
{
    @autoreleasepool
    {
        AVAudioSession* session = [AVAudioSession sharedInstance];
        NSError* error = nil;

        [session setCategory:AVAudioSessionCategoryAmbient error:&error];
        if(error)
            NSLog(@"TIC-80 audio session category failed: %@", error);

        error = nil;
        [session setActive:YES error:&error];
        if(error)
            NSLog(@"TIC-80 audio session activation failed: %@", error);
    }
}

const char* tic80_ios_take_pending_cart_path(void)
{
    @synchronized([UIApplication sharedApplication])
    {
        if(!pending_cart_path)
            return NULL;

        strncpy(pending_cart_path_buffer, pending_cart_path.UTF8String, sizeof(pending_cart_path_buffer) - 1);
        pending_cart_path_buffer[sizeof(pending_cart_path_buffer) - 1] = '\0';
        pending_cart_path = nil;
        return pending_cart_path_buffer;
    }
}

void tic80_ios_load_cart(const char* path)
{
    if(!path || !*path)
        return;

    if((SDL_WasInit(SDL_INIT_VIDEO) & SDL_INIT_VIDEO) == 0)
    {
        @synchronized([UIApplication sharedApplication])
        {
            pending_cart_path = [NSString stringWithUTF8String:path];
        }

        return;
    }

    SDL_Event event;
    SDL_zero(event);
    event.type = SDL_DROPFILE;
    event.drop.file = SDL_strdup(path);

    if(SDL_PushEvent(&event) < 0)
        SDL_free(event.drop.file);
}

void tic80_ios_safe_area_insets(int* top, int* left, int* bottom, int* right)
{
    __block UIEdgeInsets insets = UIEdgeInsetsZero;
    void (^read_insets)(void) = ^{
        UIWindow* window = tic80_ios_active_window();

        if(window)
            insets = window.safeAreaInsets;
    };

    if([NSThread isMainThread])
        read_insets();
    else
        dispatch_sync(dispatch_get_main_queue(), read_insets);

    if(top) *top = (int)(insets.top + 0.5f);
    if(left) *left = (int)(insets.left + 0.5f);
    if(bottom) *bottom = (int)(insets.bottom + 0.5f);
    if(right) *right = (int)(insets.right + 0.5f);
}

bool tic80_ios_import_url(NSURL* url)
{
    if(!url)
        return false;

    BOOL scoped = [url startAccessingSecurityScopedResource];
    NSFileManager* manager = [NSFileManager defaultManager];
    NSString* extension = url.pathExtension.lowercaseString;

    if(![extension isEqualToString:@"tic"])
    {
        if(scoped)
            [url stopAccessingSecurityScopedResource];

        return false;
    }

    NSString* destination = tic80_ios_unique_destination(url.lastPathComponent);
    NSError* error = nil;

    [manager copyItemAtURL:url toURL:[NSURL fileURLWithPath:destination] error:&error];

    if(scoped)
        [url stopAccessingSecurityScopedResource];

    if(error)
    {
        NSLog(@"TIC-80 failed to import %@: %@", url, error);
        return false;
    }

    tic80_ios_load_cart(destination.UTF8String);
    return true;
}

@interface SDLUIKitDelegate : NSObject <UIApplicationDelegate>
@end

@implementation SDLUIKitDelegate (TIC80Documents)

- (BOOL)application:(UIApplication*)application openURL:(NSURL*)url options:(NSDictionary<UIApplicationOpenURLOptionsKey, id>*)options
{
    (void)application;
    (void)options;
    return tic80_ios_import_url(url);
}

@end
