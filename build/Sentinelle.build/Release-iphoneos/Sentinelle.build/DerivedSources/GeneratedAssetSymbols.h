#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.sebastiendaguin.-MySentry";

/// The "Silver" asset catalog color resource.
static NSString * const ACColorNameSilver AC_SWIFT_PRIVATE = @"Silver";

/// The "customBackground" asset catalog color resource.
static NSString * const ACColorNameCustomBackground AC_SWIFT_PRIVATE = @"customBackground";

/// The "customBlue" asset catalog color resource.
static NSString * const ACColorNameCustomBlue AC_SWIFT_PRIVATE = @"customBlue";

/// The "customWhite" asset catalog color resource.
static NSString * const ACColorNameCustomWhite AC_SWIFT_PRIVATE = @"customWhite";

/// The "gold" asset catalog color resource.
static NSString * const ACColorNameGold AC_SWIFT_PRIVATE = @"gold";

/// The "lightGold" asset catalog color resource.
static NSString * const ACColorNameLightGold AC_SWIFT_PRIVATE = @"lightGold";

/// The "metallicGold" asset catalog color resource.
static NSString * const ACColorNameMetallicGold AC_SWIFT_PRIVATE = @"metallicGold";

/// The "suggestionPurple" asset catalog color resource.
static NSString * const ACColorNameSuggestionPurple AC_SWIFT_PRIVATE = @"suggestionPurple";

/// The "Noir" asset catalog image resource.
static NSString * const ACImageNameNoir AC_SWIFT_PRIVATE = @"Noir";

/// The "kh3" asset catalog image resource.
static NSString * const ACImageNameKh3 AC_SWIFT_PRIVATE = @"kh3";

/// The "logoApp" asset catalog image resource.
static NSString * const ACImageNameLogoApp AC_SWIFT_PRIVATE = @"logoApp";

/// The "monLogo" asset catalog image resource.
static NSString * const ACImageNameMonLogo AC_SWIFT_PRIVATE = @"monLogo";

#undef AC_SWIFT_PRIVATE
