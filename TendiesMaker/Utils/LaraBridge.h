#ifndef PocketForgeLaraBridge_h
#define PocketForgeLaraBridge_h
#import <Foundation/Foundation.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Состояние и натив-элементы Lara-only (iOS 18 beta).
NSDictionary *_Nullable pflara_status(void);
BOOL pflara_prepare(BOOL allowUnsafe);
BOOL pflara_run_exploit(void);
NSDictionary *_Nullable pflara_step(BOOL sbx, BOOL vfs);
void pflara_shutdown(void);
long pflara_device_supported(void);

#ifdef __cplusplus
}
#endif
#endif