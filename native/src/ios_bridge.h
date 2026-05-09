#ifndef TIC80_IOS_BRIDGE_H
#define TIC80_IOS_BRIDGE_H

#include <stdbool.h>

#ifdef __OBJC__
@class NSURL;
#endif

#ifdef __cplusplus
extern "C" {
#endif

const char* tic80_ios_documents_path(void);
void tic80_ios_prepare_audio_session(void);
const char* tic80_ios_take_pending_cart_path(void);
void tic80_ios_load_cart(const char* path);
void tic80_ios_safe_area_insets(int* top, int* left, int* bottom, int* right);

#ifdef __OBJC__
bool tic80_ios_import_url(NSURL* url);
#endif

#ifdef __cplusplus
}
#endif

#endif
