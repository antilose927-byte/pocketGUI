//
//  lara-Bridging-Header.h
//  lara
//

#include <TargetConditionals.h>
@import UIKit;
#import "Hotd0g/Hotd0gShim.h"
#import "WorseQuery/WorseQueryBridge.h"
#import "Utils/LaraBridge.h"
#import "Utils/LaraVarCleanBridge.h"
#import <Foundation/Foundation.h>

// Lara kexploit sources and their prebuilt dylibs target iOS devices only.
// The simulator build compiles a simulator-safe LaraBridge stub instead.
#if !TARGET_OS_SIMULATOR
#import "darksword.h"
#import "offsets.h"
#import "utils.h"
#import "vnode.h"
#import "apfs.h"
#import "vfs.h"
#import "sbx.h"
#import "IconServices.h"
#import "rc.h"
#import "RemoteCall.h"
#import "decrypt.h"
#import "persistence.h"
#import "ota.h"
#import "screentime.h"

#import <zlib.h>

long findcachedataoff(const char *mgkey);
void LaraClearIconCache(void);

@interface UIDevice(Private)
+ (BOOL)_hasHomeButton;
@end

void test(NSString *path);
#endif

