#import <UIKit/UIKit.h>

#import "SDL_main.h"
#import "ios_bridge.h"

extern int tic80_sdl_main(int argc, char* argv[]);

int main(int argc, char* argv[])
{
    @autoreleasepool
    {
        return SDL_UIKitRunApp(argc, argv, tic80_sdl_main);
    }
}
