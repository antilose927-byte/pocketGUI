#import "LaraBridge.h"
#import <UIKit/UIKit.h>
#import <TargetConditionals.h>

static NSString *const kPFLastError = @"pflara.lastError";
static NSString *const kPFRunState = @"pflara.runState";
static NSString *const kPFPrepared = @"pflara.prepared";

static BOOL pflara_ios18(void) {
    NSInteger major = [[[UIDevice currentDevice] systemVersion] componentsSeparatedByString:@"."].firstObject.integerValue;
    return major == 18;
}

#if TARGET_OS_SIMULATOR

// The prebuilt Lara libraries contain only iOS device slices and kexploit is
// intentionally not built for the simulator. Keep the same public bridge so
// the app and XCTest host can link and run on iOS Simulator without loading
// incompatible device binaries.
static NSString *const kPFSimulatorMessage = @"Lara недоступна в iOS Simulator: её библиотеки собраны только для iPhone (iOS 18).";

long pflara_device_supported(void) {
    return 0;
}

NSDictionary *_Nullable pflara_status(void) {
    return @{
        @"ios18": @(pflara_ios18()),
        @"supported": @NO,
        @"machine": @"ios-simulator",
        @"prepared": @NO,
        @"kernelReady": @NO,
        @"lastError": kPFSimulatorMessage,
        @"runState": @"unavailable",
    };
}

BOOL pflara_prepare(BOOL allowUnsafe) {
    (void)allowUnsafe;
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:kPFSimulatorMessage forKey:kPFLastError];
    [d setObject:@"unavailable" forKey:kPFRunState];
    [d removeObjectForKey:kPFPrepared];
    return NO;
}

BOOL pflara_run_exploit(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:kPFSimulatorMessage forKey:kPFLastError];
    [d setObject:@"unavailable" forKey:kPFRunState];
    [d removeObjectForKey:kPFPrepared];
    return NO;
}

NSDictionary *_Nullable pflara_step(BOOL sbx, BOOL vfs) {
    (void)sbx;
    (void)vfs;
    return @{ @"ok": @NO, @"error": kPFSimulatorMessage };
}

void pflara_shutdown(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:@"idle" forKey:kPFRunState];
    [d removeObjectForKey:kPFPrepared];
    [d removeObjectForKey:kPFLastError];
}

#else

#import <sys/sysctl.h>
#import "offsets.h"
#import "darksword.h"
#import "utils.h"
#import "pe/sbx.h"
#import "pe/vfs.h"
#import "pe/rc.h"

// Импорты darksword и пр. доступны из проекта v35 (kexploit/), включены в target.

static NSString *pflara_machine(void) {
    char buf[128] = {0};
    size_t len = sizeof(buf);
    if (sysctlbyname("hw.machine", buf, &len, NULL, 0) != 0) return @"unknown";
    return [NSString stringWithUTF8String:buf] ?: @"unknown";
}

long pflara_device_supported(void) {
    if (!pflara_ios18()) return 0;
    NSString *machine = pflara_machine();
    if ([machine hasPrefix:@"iPhone18,"] || [machine hasPrefix:@"Mac13,"]) return -1;
    return 1;
}

NSDictionary *_Nullable pflara_status(void) {
    BOOL prepared = [[NSUserDefaults standardUserDefaults] boolForKey:kPFPrepared];
    @try {
        return @{
            @"ios18": @(pflara_ios18()),
            @"supported": @(pflara_device_supported() == 1),
            @"machine": pflara_machine(),
            @"prepared": @(prepared),
            @"kernelReady": @(ds_is_ready()),
            @"lastError": [[NSUserDefaults standardUserDefaults] stringForKey:kPFLastError] ?: @"",
            @"runState": [[NSUserDefaults standardUserDefaults] stringForKey:kPFRunState] ?: @"idle",
        };
    } @catch (NSException *ex) {
        return @{ @"ios18": @NO, @"supported": @NO, @"machine": @"unknown", @"prepared": @NO,
                  @"kernelReady": @NO, @"lastError": ex.reason ?: ex.name, @"runState": @"failed" };
    }
}

BOOL pflara_prepare(BOOL allowUnsafe) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    if (!pflara_ios18() || pflara_device_supported() != 1) {
        [d setObject:@"Lara поддерживает только iOS 18 (и не M5/A19)" forKey:kPFLastError];
        return NO;
    }
    if (!allowUnsafe) {
        [d setObject:@"Функции Lara требуют расширения прав (DarkSword). Включи разрешение Lara в настройках перед запуском." forKey:kPFLastError];
        return NO;
    }
    @try {
        init_offsets();
    } @catch (NSException *ex) {
        [d setObject:[NSString stringWithFormat:@"init_offsets: %@", ex.reason ?: ex.name] forKey:kPFLastError];
        return NO;
    }
    [d setObject:@YES forKey:kPFPrepared];
    [d setObject:@"prepared" forKey:kPFRunState];
    [d removeObjectForKey:kPFLastError];
    [d synchronize];
    return YES;
}

BOOL pflara_run_exploit(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    if (!pflara_ios18() || pflara_device_supported() != 1) return NO;
    if (![d boolForKey:kPFPrepared]) {
        [d setObject:@"Сначала подготовь Lara кнопкой «Подготовить»." forKey:kPFLastError];
        return NO;
    }
    [d setObject:@"running" forKey:kPFRunState];
    int result = -1;
    @try {
        result = ds_run();
    } @catch (NSException *ex) {
        [d setObject:[NSString stringWithFormat:@"ds_run: %@", ex.reason ?: ex.name] forKey:kPFLastError];
        [d setObject:@"failed" forKey:kPFRunState];
        return NO;
    }
    BOOL ok = result == 0 && ds_is_ready();
    [d setObject:(ok ? @"ready" : @"failed") forKey:kPFRunState];
    if (!ok) [d setObject:[NSString stringWithFormat:@"ds_run возвратил %d", result] forKey:kPFLastError];
    else [d removeObjectForKey:kPFLastError];
    [d synchronize];
    return ok;
}

NSDictionary *_Nullable pflara_step(BOOL sbx, BOOL vfs) {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    if (!ds_is_ready()) {
        out[@"ok"] = @NO;
        out[@"error"] = @"Ядро ещё не готово: сначала выполни запуск Lara.";
        return out;
    }
    BOOL ok = YES;
    if (sbx) {
        uint64_t selfProc = ds_get_our_proc();
        int r = selfProc ? sbx_escape(selfProc) : -1;
        out[@"sbx"] = @(r == 0);
        ok = ok && (r == 0);
    }
    if (vfs) {
        int v = vfs_init();
        out[@"vfs"] = @(v == 0 && vfs_isready());
        ok = ok && v == 0 && vfs_isready();
    }
    out[@"ok"] = @(ok);
    if (!ok) [d setObject:@"Не удалось расширить доступ (см. журнал)." forKey:kPFLastError];
    return out;
}

void pflara_shutdown(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:@"idle" forKey:kPFRunState];
    [d removeObjectForKey:kPFPrepared];
    [d removeObjectForKey:kPFLastError];
}

#endif
