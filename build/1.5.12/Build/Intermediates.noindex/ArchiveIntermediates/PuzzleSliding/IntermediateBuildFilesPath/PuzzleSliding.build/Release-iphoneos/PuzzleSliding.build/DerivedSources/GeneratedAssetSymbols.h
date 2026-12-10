#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"quy.PuzzleSliding";

/// The "AccentColor" asset catalog color resource.
static NSString * const ACColorNameAccentColor AC_SWIFT_PRIVATE = @"AccentColor";

/// The "backgound" asset catalog image resource.
static NSString * const ACImageNameBackgound AC_SWIFT_PRIVATE = @"backgound";

/// The "iTunesArtwork" asset catalog image resource.
static NSString * const ACImageNameITunesArtwork AC_SWIFT_PRIVATE = @"iTunesArtwork";

/// The "itembackground" asset catalog image resource.
static NSString * const ACImageNameItembackground AC_SWIFT_PRIVATE = @"itembackground";

/// The "splashImage" asset catalog image resource.
static NSString * const ACImageNameSplashImage AC_SWIFT_PRIVATE = @"splashImage";

/// The "stone-texture-background" asset catalog image resource.
static NSString * const ACImageNameStoneTextureBackground AC_SWIFT_PRIVATE = @"stone-texture-background";

#undef AC_SWIFT_PRIVATE
