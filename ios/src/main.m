// 自适应车辆固件修复 iOS v6.8.10 (Set OTA)
// Ported from Android public build v6.8.10 (Mzmix2024 only):
//   VehicleBleClient, VehicleHandshakeActivity, LightingProtocol,
//   PowerDiagnosticProtocol, PowerPeakProtocol, DisplayCapProtocol,
//   TftWifiOtaClient, Encryption2. Reachable MZMIX2024 features only.
// Built without an Apple SDK: minimal declarations, hand-written .tbd stubs.
// Manual retain/release.
typedef unsigned long size_t;
typedef unsigned char uint8_t;
typedef unsigned short uint16_t;
typedef unsigned int uint32_t;
typedef unsigned long long uint64_t;
typedef int int32_t;
typedef short int16_t;
typedef _Bool bool;
#define true 1
#define false 0
#define NULL ((void *)0)

typedef signed char BOOL;
#define YES ((BOOL)1)
#define NO ((BOOL)0)
typedef struct objc_object *id;
typedef struct objc_class *Class;
typedef struct objc_selector *SEL;
#define nil ((id)0)
#define Nil ((Class)0)
typedef double CGFloat;
typedef long NSInteger;
typedef unsigned long NSUInteger;
typedef struct { CGFloat x, y; } CGPoint;
typedef struct { CGFloat width, height; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;
typedef struct { NSUInteger location, length; } NSRange;
static inline CGRect CGRectMake(CGFloat x, CGFloat y, CGFloat w, CGFloat h) {
    CGRect r; r.origin.x = x; r.origin.y = y; r.size.width = w; r.size.height = h; return r;
}
static inline CGSize CGSizeMake(CGFloat w, CGFloat h) { CGSize s; s.width = w; s.height = h; return s; }
static inline NSRange NSMakeRange(NSUInteger l, NSUInteger n) { NSRange r; r.location = l; r.length = n; return r; }

extern void *memcpy(void *, const void *, size_t);
extern void *memset(void *, int, size_t);
extern int memcmp(const void *, const void *, size_t);
extern size_t strlen(const char *);
extern void arc4random_buf(void *, size_t);
extern int usleep(unsigned int);
extern double floor(double);

@class NSString, NSData, NSNumber, NSArray, NSDictionary, NSError, NSURL;

@interface NSObject {
    Class isa;
}
+ (id)alloc;
+ (Class)class;
- (id)init;
- (id)retain;
- (void)release;
- (id)autorelease;
- (BOOL)isEqual:(id)other;
- (NSUInteger)hash;
- (NSString *)description;
- (BOOL)respondsToSelector:(SEL)s;
- (BOOL)isKindOfClass:(Class)c;
- (id)performSelector:(SEL)s withObject:(id)o afterDelay:(double)d;
- (void)performSelectorOnMainThread:(SEL)s withObject:(id)o waitUntilDone:(BOOL)w;
+ (void)cancelPreviousPerformRequestsWithTarget:(id)t selector:(SEL)s object:(id)o;
@end

@interface NSString : NSObject
+ (id)stringWithFormat:(NSString *)fmt, ...;
+ (id)stringWithUTF8String:(const char *)s;
- (NSUInteger)length;
- (const char *)UTF8String;
- (BOOL)hasPrefix:(NSString *)p;
- (BOOL)isEqualToString:(NSString *)s;
- (NSString *)substringFromIndex:(NSUInteger)i;
- (NSString *)uppercaseString;
- (NSString *)stringByAppendingString:(NSString *)s;
@end

@interface NSData : NSObject
+ (id)dataWithBytes:(const void *)b length:(NSUInteger)n;
+ (id)dataWithContentsOfFile:(NSString *)p;
+ (id)dataWithContentsOfURL:(NSURL *)u;
- (const void *)bytes;
- (NSUInteger)length;
- (NSData *)subdataWithRange:(NSRange)r;
@end
@interface NSMutableData : NSData
+ (id)data;
+ (id)dataWithData:(NSData *)d;
- (void)appendData:(NSData *)d;
- (void)appendBytes:(const void *)b length:(NSUInteger)n;
- (void)setLength:(NSUInteger)n;
- (void *)mutableBytes;
@end
@interface NSNumber : NSObject
+ (id)numberWithBool:(BOOL)v;
+ (id)numberWithInt:(int)v;
- (BOOL)boolValue;
- (int)intValue;
@end
@interface NSArray : NSObject
- (NSUInteger)count;
- (id)objectAtIndex:(NSUInteger)i;
@end
@interface NSMutableArray : NSArray
+ (id)array;
- (void)addObject:(id)o;
- (void)removeAllObjects;
- (void)removeObjectAtIndex:(NSUInteger)i;
- (void)insertObject:(id)o atIndex:(NSUInteger)i;
@end
@interface NSDictionary : NSObject
- (id)objectForKey:(id)k;
@end
@interface NSMutableDictionary : NSDictionary
+ (id)dictionary;
- (void)setObject:(id)o forKey:(id)k;
- (void)removeObjectForKey:(id)k;
@end
@interface NSUserDefaults : NSObject
+ (id)standardUserDefaults;
- (id)objectForKey:(NSString *)k;
- (void)setObject:(id)o forKey:(NSString *)k;
- (void)setBool:(BOOL)v forKey:(NSString *)k;
- (BOOL)boolForKey:(NSString *)k;
- (BOOL)synchronize;
@end
@interface NSUUID : NSObject
- (NSString *)UUIDString;
@end
@interface NSTimer : NSObject
+ (id)scheduledTimerWithTimeInterval:(double)t target:(id)tg selector:(SEL)s userInfo:(id)u repeats:(BOOL)r;
- (void)invalidate;
@end
@interface NSAutoreleasePool : NSObject
- (void)drain;
@end
@interface NSError : NSObject
- (NSString *)localizedDescription;
- (NSInteger)code;
- (NSString *)domain;
@end
@interface NSDate : NSObject
+ (id)date;
- (double)timeIntervalSince1970;
@end
@interface NSURL : NSObject
- (NSString *)lastPathComponent;
- (NSString *)path;
- (BOOL)startAccessingSecurityScopedResource;
- (void)stopAccessingSecurityScopedResource;
@end
@interface NSBundle : NSObject
+ (id)mainBundle;
- (NSString *)bundlePath;
- (NSString *)pathForResource:(NSString *)n ofType:(NSString *)t;
@end

// ---- UIKit (minimal) ----
@class UIColor, UIFont, UIView, UILabel, UIButton, UISwitch, CALayer, UISlider;
@interface CALayer : NSObject
- (void)setCornerRadius:(CGFloat)r;
- (void)setMasksToBounds:(BOOL)b;
- (void)setBorderWidth:(CGFloat)w;
- (void)setBorderColor:(id)c;
@end
@interface UIResponder : NSObject
@end
@interface UIView : UIResponder
- (id)initWithFrame:(CGRect)f;
- (void)addSubview:(UIView *)v;
- (void)removeFromSuperview;
- (void)setBackgroundColor:(UIColor *)c;
- (void)setFrame:(CGRect)f;
- (CGRect)frame;
- (CGRect)bounds;
- (CALayer *)layer;
- (void)setAutoresizingMask:(NSUInteger)m;
- (void)setAlpha:(CGFloat)a;
- (void)setUserInteractionEnabled:(BOOL)b;
- (void)setHidden:(BOOL)h;
- (BOOL)isHidden;
- (void)setTag:(NSInteger)t;
- (NSArray *)subviews;
- (NSInteger)tag;
@end
@interface UIScrollView : UIView
- (void)setContentSize:(CGSize)s;
- (void)setShowsVerticalScrollIndicator:(BOOL)b;
@end
@interface UILabel : UIView
- (void)setText:(NSString *)t;
- (NSString *)text;
- (void)setFont:(UIFont *)f;
- (void)setTextColor:(UIColor *)c;
- (void)setNumberOfLines:(NSInteger)n;
- (void)setTextAlignment:(NSInteger)a;
@end
@interface UIButton : UIView
+ (id)buttonWithType:(NSInteger)t;
- (void)setTitle:(NSString *)t forState:(NSUInteger)s;
- (void)setTitleColor:(UIColor *)c forState:(NSUInteger)s;
- (UILabel *)titleLabel;
- (void)addTarget:(id)t action:(SEL)a forControlEvents:(NSUInteger)e;
- (void)setEnabled:(BOOL)b;
- (void)setContentHorizontalAlignment:(NSInteger)a;
@end
@interface UISwitch : UIView
- (void)setOn:(BOOL)on animated:(BOOL)a;
- (BOOL)isOn;
- (void)addTarget:(id)t action:(SEL)a forControlEvents:(NSUInteger)e;
- (void)setOnTintColor:(UIColor *)c;
- (void)setEnabled:(BOOL)b;
@end
@interface UISlider : UIView
- (void)setMinimumValue:(float)v;
- (void)setMaximumValue:(float)v;
- (void)setValue:(float)v animated:(BOOL)a;
- (float)value;
- (void)addTarget:(id)t action:(SEL)a forControlEvents:(NSUInteger)e;
- (void)setEnabled:(BOOL)b;
- (void)setMinimumTrackTintColor:(UIColor *)c;
@end
@interface UIColor : NSObject
+ (id)colorWithRed:(CGFloat)r green:(CGFloat)g blue:(CGFloat)b alpha:(CGFloat)a;
+ (id)whiteColor;
+ (id)clearColor;
- (id)CGColor;
@end
@interface UIFont : NSObject
+ (id)fontWithName:(NSString *)n size:(CGFloat)s;
+ (id)systemFontOfSize:(CGFloat)s;
+ (id)boldSystemFontOfSize:(CGFloat)s;
@end
@interface UIScreen : NSObject
+ (id)mainScreen;
- (CGRect)bounds;
@end
@interface UIViewController : UIResponder
- (UIView *)view;
- (void)viewDidLoad;
- (void)presentViewController:(UIViewController *)vc animated:(BOOL)a completion:(id)c;
- (void)dismissViewControllerAnimated:(BOOL)a completion:(id)c;
- (void)setModalPresentationStyle:(NSInteger)s;
- (void)setPreferredContentSize:(CGSize)s;
@end
@interface UIAlertAction : NSObject
+ (id)actionWithTitle:(NSString *)t style:(NSInteger)s handler:(id)h;
@end
@interface UIAlertController : UIViewController
+ (id)alertControllerWithTitle:(NSString *)t message:(NSString *)m preferredStyle:(NSInteger)s;
- (void)addAction:(UIAlertAction *)a;
@end
@interface UIDocumentPickerViewController : UIViewController
- (id)initWithDocumentTypes:(NSArray *)t inMode:(NSInteger)m;
- (void)setDelegate:(id)d;
- (void)setAllowsMultipleSelection:(BOOL)b;
@end
@interface UIWindow : UIView
- (void)setRootViewController:(UIViewController *)vc;
- (void)makeKeyAndVisible;
@end
@interface UIApplication : UIResponder
+ (id)sharedApplication;
- (BOOL)openURL:(NSURL *)u;
@end
extern int UIApplicationMain(int argc, char **argv, NSString *principal, NSString *delegate);

// ---- CoreBluetooth (minimal) ----
@class CBCentralManager, CBPeripheral, CBService, CBCharacteristic, CBUUID;
extern NSString *const CBAdvertisementDataLocalNameKey;
@interface CBUUID : NSObject
+ (id)UUIDWithString:(NSString *)s;
- (NSString *)UUIDString;
@end
@interface CBCharacteristic : NSObject
- (CBUUID *)UUID;
- (NSUInteger)properties;
- (NSData *)value;
@end
@interface CBService : NSObject
- (CBUUID *)UUID;
- (NSArray *)characteristics;
@end
@interface CBPeripheral : NSObject
- (NSString *)name;
- (NSUUID *)identifier;
- (void)setDelegate:(id)d;
- (void)discoverServices:(NSArray *)s;
- (NSArray *)services;
- (void)discoverCharacteristics:(NSArray *)c forService:(CBService *)s;
- (void)writeValue:(NSData *)d forCharacteristic:(CBCharacteristic *)c type:(NSInteger)t;
- (void)setNotifyValue:(BOOL)b forCharacteristic:(CBCharacteristic *)c;
- (NSInteger)state;
- (NSUInteger)maximumWriteValueLengthForType:(NSInteger)t;
- (BOOL)canSendWriteWithoutResponse;
@end
@interface CBCentralManager : NSObject
- (id)initWithDelegate:(id)d queue:(id)q;
- (void)scanForPeripheralsWithServices:(NSArray *)s options:(NSDictionary *)o;
- (void)stopScan;
- (void)connectPeripheral:(CBPeripheral *)p options:(NSDictionary *)o;
- (void)cancelPeripheralConnection:(CBPeripheral *)p;
- (NSInteger)state;
@end

// ---- NetworkExtension hotspot (minimal) ----
@interface NEHotspotConfiguration : NSObject
- (id)initWithSSID:(NSString *)ssid passphrase:(NSString *)pass isWEP:(BOOL)wep;
- (void)setJoinOnce:(BOOL)b;
@end
@interface NEHotspotConfigurationManager : NSObject
+ (id)sharedManager;
- (void)applyConfiguration:(NEHotspotConfiguration *)c completionHandler:(id)h;
- (void)removeConfigurationForSSID:(NSString *)ssid;
@end
// ---- SHA-1 (public-domain style implementation) ----
typedef struct { uint32_t h[5]; uint64_t len; uint8_t buf[64]; size_t buflen; } SHA1Ctx;
static uint32_t rol32(uint32_t v, int n) { return (v << n) | (v >> (32 - n)); }
static void sha1Block(SHA1Ctx *c, const uint8_t *p) {
    uint32_t w[80];
    for (int i = 0; i < 16; i++)
        w[i] = ((uint32_t)p[i*4] << 24) | ((uint32_t)p[i*4+1] << 16) | ((uint32_t)p[i*4+2] << 8) | p[i*4+3];
    for (int i = 16; i < 80; i++) w[i] = rol32(w[i-3] ^ w[i-8] ^ w[i-14] ^ w[i-16], 1);
    uint32_t a=c->h[0],b=c->h[1],d=c->h[2],e=c->h[3],f=c->h[4];
    for (int i = 0; i < 80; i++) {
        uint32_t k, g;
        if (i < 20) { k = 0x5A827999; g = (b & d) | ((~b) & e); }
        else if (i < 40) { k = 0x6ED9EBA1; g = b ^ d ^ e; }
        else if (i < 60) { k = 0x8F1BBCDC; g = (b & d) | (b & e) | (d & e); }
        else { k = 0xCA62C1D6; g = b ^ d ^ e; }
        uint32_t tmp = rol32(a,5) + g + f + k + w[i];
        f = e; e = d; d = rol32(b,30); b = a; a = tmp;
    }
    c->h[0]+=a; c->h[1]+=b; c->h[2]+=d; c->h[3]+=e; c->h[4]+=f;
}
static void sha1(const uint8_t *data, size_t n, uint8_t out[20]) {
    SHA1Ctx c; c.h[0]=0x67452301; c.h[1]=0xEFCDAB89; c.h[2]=0x98BADCFE; c.h[3]=0x10325476; c.h[4]=0xC3D2E1F0;
    c.len = n; c.buflen = 0;
    while (n >= 64) { sha1Block(&c, data); data += 64; n -= 64; }
    memcpy(c.buf, data, n); c.buflen = n;
    uint64_t bits = c.len * 8;
    c.buf[c.buflen++] = 0x80;
    if (c.buflen > 56) { while (c.buflen < 64) c.buf[c.buflen++] = 0; sha1Block(&c, c.buf); c.buflen = 0; }
    while (c.buflen < 56) c.buf[c.buflen++] = 0;
    for (int i = 7; i >= 0; i--) c.buf[c.buflen++] = (uint8_t)(bits >> (i * 8));
    sha1Block(&c, c.buf);
    for (int i = 0; i < 5; i++) {
        out[i*4] = c.h[i] >> 24; out[i*4+1] = c.h[i] >> 16; out[i*4+2] = c.h[i] >> 8; out[i*4+3] = c.h[i];
    }
}

// ---- AES-128 encrypt block ----
static const uint8_t kSbox[256] = {
 0x63,0x7c,0x77,0x7b,0xf2,0x6b,0x6f,0xc5,0x30,0x01,0x67,0x2b,0xfe,0xd7,0xab,0x76,
 0xca,0x82,0xc9,0x7d,0xfa,0x59,0x47,0xf0,0xad,0xd4,0xa2,0xaf,0x9c,0xa4,0x72,0xc0,
 0xb7,0xfd,0x93,0x26,0x36,0x3f,0xf7,0xcc,0x34,0xa5,0xe5,0xf1,0x71,0xd8,0x31,0x15,
 0x04,0xc7,0x23,0xc3,0x18,0x96,0x05,0x9a,0x07,0x12,0x80,0xe2,0xeb,0x27,0xb2,0x75,
 0x09,0x83,0x2c,0x1a,0x1b,0x6e,0x5a,0xa0,0x52,0x3b,0xd6,0xb3,0x29,0xe3,0x2f,0x84,
 0x53,0xd1,0x00,0xed,0x20,0xfc,0xb1,0x5b,0x6a,0xcb,0xbe,0x39,0x4a,0x4c,0x58,0xcf,
 0xd0,0xef,0xaa,0xfb,0x43,0x4d,0x33,0x85,0x45,0xf9,0x02,0x7f,0x50,0x3c,0x9f,0xa8,
 0x51,0xa3,0x40,0x8f,0x92,0x9d,0x38,0xf5,0xbc,0xb6,0xda,0x21,0x10,0xff,0xf3,0xd2,
 0xcd,0x0c,0x13,0xec,0x5f,0x97,0x44,0x17,0xc4,0xa7,0x7e,0x3d,0x64,0x5d,0x19,0x73,
 0x60,0x81,0x4f,0xdc,0x22,0x2a,0x90,0x88,0x46,0xee,0xb8,0x14,0xde,0x5e,0x0b,0xdb,
 0xe0,0x32,0x3a,0x0a,0x49,0x06,0x24,0x5c,0xc2,0xd3,0xac,0x62,0x91,0x95,0xe4,0x79,
 0xe7,0xc8,0x37,0x6d,0x8d,0xd5,0x4e,0xa9,0x6c,0x56,0xf4,0xea,0x65,0x7a,0xae,0x08,
 0xba,0x78,0x25,0x2e,0x1c,0xa6,0xb4,0xc6,0xe8,0xdd,0x74,0x1f,0x4b,0xbd,0x8b,0x8a,
 0x70,0x3e,0xb5,0x66,0x48,0x03,0xf6,0x0e,0x61,0x35,0x57,0xb9,0x86,0xc1,0x1d,0x9e,
 0xe1,0xf8,0x98,0x11,0x69,0xd9,0x8e,0x94,0x9b,0x1e,0x87,0xe9,0xce,0x55,0x28,0xdf,
 0x8c,0xa1,0x89,0x0d,0xbf,0xe6,0x42,0x68,0x41,0x99,0x2d,0x0f,0xb0,0x54,0xbb,0x16 };
static const uint8_t kRcon[10] = {0x01,0x02,0x04,0x08,0x10,0x20,0x40,0x80,0x1b,0x36};
static uint8_t xtime(uint8_t x) { return (x << 1) ^ ((x & 0x80) ? 0x1b : 0); }
static void aesBlock(const uint8_t key[16], const uint8_t in[16], uint8_t out[16]) {
    uint8_t rk[176];
    memcpy(rk, key, 16);
    for (int i = 4; i < 44; i++) {
        uint8_t t[4]; memcpy(t, rk + (i-1)*4, 4);
        if (i % 4 == 0) {
            uint8_t r = t[0];
            t[0] = kSbox[t[1]] ^ kRcon[i/4 - 1]; t[1] = kSbox[t[2]]; t[2] = kSbox[t[3]]; t[3] = kSbox[r];
        }
        for (int j = 0; j < 4; j++) rk[i*4+j] = rk[(i-4)*4+j] ^ t[j];
    }
    uint8_t s[16];
    for (int i = 0; i < 16; i++) s[i] = in[i] ^ rk[i];
    for (int round = 1; round <= 10; round++) {
        for (int i = 0; i < 16; i++) s[i] = kSbox[s[i]];
        uint8_t t[16];
        for (int r = 0; r < 4; r++)
            for (int c = 0; c < 4; c++)
                t[c*4+r] = s[((c+r)%4)*4+r];
        memcpy(s, t, 16);
        if (round < 10) {
            for (int c = 0; c < 4; c++) {
                uint8_t *a = s + c*4;
                uint8_t a0=a[0],a1=a[1],a2=a[2],a3=a[3];
                a[0] = xtime(a0) ^ (xtime(a1)^a1) ^ a2 ^ a3;
                a[1] = a0 ^ xtime(a1) ^ (xtime(a2)^a2) ^ a3;
                a[2] = a0 ^ a1 ^ xtime(a2) ^ (xtime(a3)^a3);
                a[3] = (xtime(a0)^a0) ^ a1 ^ a2 ^ xtime(a3);
            }
        }
        for (int i = 0; i < 16; i++) s[i] ^= rk[round*16+i];
    }
    memcpy(out, s, 16);
}

// ---- Encryption2 (Encryption2.java) ----
static const uint8_t kApkConstant[16] = {
    0x97,0xCF,0xB8,0x02,0x84,0x41,0x43,0xDE,0x56,0x00,0x2B,0x3B,0x34,0x78,0x0A,0x5D };
typedef struct {
    uint8_t first16[16];
    uint8_t fallback[16];
    uint8_t initialMask[16];
    uint8_t sessionKey[16];
    uint8_t auth[16];
    BOOL hasSession;
} Enc2;
static void enc2Init(Enc2 *e, const char *name) {
    memset(e, 0, sizeof(*e));
    size_t n = name ? strlen(name) : 0;
    for (size_t i = 0; i < n && i < 16; i++)
        e->first16[i] = (uint8_t)name[i] <= 0x7F ? (uint8_t)name[i] : '?';
    if (n > 16) {
        for (int i = 0; i < 16; i++) {
            uint8_t ch = (uint8_t)name[n-16+i];
            e->fallback[i] = ch <= 0x7F ? ch : '?';
        }
    } else memcpy(e->fallback, e->first16, 16);
    uint8_t buf[32]; memcpy(buf, e->first16, 16); memcpy(buf+16, kApkConstant, 16);
    uint8_t digest[20]; sha1(buf, 32, digest);
    aesBlock(digest, kApkConstant, e->initialMask);
}
static void enc2Establish(Enc2 *e, const uint8_t password[16], const uint8_t auth[16]) {
    uint8_t buf[32]; memcpy(buf, password, 16); memcpy(buf+16, auth, 16);
    uint8_t digest[20]; sha1(buf, 32, digest);
    memcpy(e->sessionKey, digest, 16);
    memcpy(e->auth, auth, 16);
    e->hasSession = YES;
}
static void enc2EstablishPairing(Enc2 *e, const uint8_t auth[16]) {
    enc2Establish(e, e->fallback, auth);
}
// returns NSData (autoreleased) or nil
static NSData *enc2EncryptInitial(Enc2 *e, const uint8_t *plain, NSUInteger n) {
    if (n < 3 || plain[0] != 0x5A || plain[1] != 0xA5) return nil;
    NSMutableData *out = [NSMutableData data];
    [out appendBytes:plain length:3];
    int sum = 0;
    for (NSUInteger i = 3; i < n; i++) {
        uint8_t v = plain[i] ^ e->initialMask[(i-3) & 15];
        [out appendBytes:&v length:1];
        sum = (sum + plain[i]) & 0xFFFF;
    }
    int comp = (~sum) & 0xFFFF;
    uint8_t tail[6] = {0, 0, (uint8_t)comp, (uint8_t)(comp >> 8), 0, 0};
    [out appendBytes:tail length:6];
    return out;
}
static NSData *enc2DecryptInitial(Enc2 *e, const uint8_t *wire, NSUInteger n) {
    if (n < 9) return nil;
    NSMutableData *out = [NSMutableData dataWithBytes:wire length:n-6];
    uint8_t *b = [out mutableBytes];
    for (NSUInteger i = 3; i < n-6; i++) b[i] ^= e->initialMask[(i-3) & 15];
    return out;
}
static void enc2Nonce(Enc2 *e, int counter, uint8_t nonce[13]) {
    memset(nonce, 0, 13);
    nonce[2] = (uint8_t)(counter >> 8);
    nonce[3] = (uint8_t)counter;
    memcpy(nonce+4, e->auth, 8);
}
static void enc2CounterXor(Enc2 *e, int counter, const uint8_t *body, NSUInteger n, uint8_t *out) {
    uint8_t nonce[13]; enc2Nonce(e, counter, nonce);
    int blockIndex = 1;
    for (NSUInteger off = 0; off < n; off += 16, blockIndex++) {
        uint8_t block[16]; memset(block, 0, 16);
        block[0] = 1; memcpy(block+1, nonce, 13); block[15] = (uint8_t)blockIndex;
        uint8_t mask[16]; aesBlock(e->sessionKey, block, mask);
        NSUInteger cnt = n - off < 16 ? n - off : 16;
        for (NSUInteger i = 0; i < cnt; i++) out[off+i] = body[off+i] ^ mask[i];
    }
}
static void enc2Mac(Enc2 *e, int counter, const uint8_t *plain, NSUInteger n, uint8_t tag[4]) {
    uint8_t nonce[13]; enc2Nonce(e, counter, nonce);
    uint8_t block[16]; memset(block, 0, 16);
    block[0] = 0x59; memcpy(block+1, nonce, 13); block[15] = (uint8_t)(n - 3);
    uint8_t state[16]; aesBlock(e->sessionKey, block, state);
    uint8_t padded[16]; memset(padded, 0, 16); memcpy(padded, plain, 3);
    for (int i = 0; i < 16; i++) padded[i] ^= state[i];
    aesBlock(e->sessionKey, padded, state);
    for (NSUInteger off = 3; off < n; off += 16) {
        uint8_t bb[16]; memset(bb, 0, 16);
        NSUInteger len = n - off < 16 ? n - off : 16;
        memcpy(bb, plain+off, len);
        for (int i = 0; i < 16; i++) bb[i] ^= state[i];
        aesBlock(e->sessionKey, bb, state);
    }
    block[0] = 1; block[15] = 0;
    uint8_t mask[16]; aesBlock(e->sessionKey, block, mask);
    for (int i = 0; i < 4; i++) tag[i] = state[i] ^ mask[i];
}
static NSData *enc2EncryptFrame(Enc2 *e, int counter, const uint8_t *plain, NSUInteger n) {
    if (!e->hasSession || n < 3 || plain[0] != 0x5A || plain[1] != 0xA5) return nil;
    if (counter < 1 || counter > 0xFFFF) return nil;
    NSMutableData *out = [NSMutableData data];
    [out appendBytes:plain length:3];
    NSUInteger bodyLen = n - 3;
    NSMutableData *body = [NSMutableData dataWithBytes:plain+3 length:bodyLen];
    enc2CounterXor(e, counter, plain+3, bodyLen, [body mutableBytes]);
    [out appendData:body];
    uint8_t tag[4]; enc2Mac(e, counter, plain, n, tag);
    [out appendBytes:tag length:4];
    uint8_t ctr[2] = {(uint8_t)(counter >> 8), (uint8_t)counter};
    [out appendBytes:ctr length:2];
    return out;
}
// returns plain NSData, sets *counterOut *validOut; nil on malformed
static NSData *enc2DecryptFrame(Enc2 *e, const uint8_t *wire, NSUInteger n, int *counterOut, BOOL *validOut) {
    if (!e->hasSession || n < 9) return nil;
    int counter = (wire[n-2] << 8) | wire[n-1];
    NSUInteger bodyLen = n - 9;
    NSMutableData *plain = [NSMutableData dataWithBytes:wire length:3];
    NSMutableData *body = [NSMutableData dataWithBytes:wire+3 length:bodyLen];
    enc2CounterXor(e, counter, wire+3, bodyLen, [body mutableBytes]);
    [plain appendData:body];
    uint8_t tag[4]; enc2Mac(e, counter, [plain bytes], [plain length], tag);
    BOOL valid = memcmp(tag, wire + n - 6, 4) == 0;
    *counterOut = counter; *validOut = valid;
    return plain;
}

// ---- DisplayCap F7 v2 (DisplayCapProtocol.java) ----
static NSData *displayCapFrame(const uint8_t *payload, NSUInteger n) {
    NSMutableData *f = [NSMutableData data];
    uint8_t head[7] = {0x5A, 0xA5, (uint8_t)n, 0x3E, 1, 0x70, 0xF7};
    [f appendBytes:head length:7];
    if (n) [f appendBytes:payload length:n];
    return f;
}
static NSData *displayCapReadRequest(void) { return displayCapFrame(NULL, 0); }
static NSData *displayCapSetRequest(BOOL enabled) {
    uint8_t p[3] = {2, (uint8_t)(enabled ? 1 : 0), 0xA5};
    return displayCapFrame(p, 3);
}
static BOOL displayCapIsReply(const uint8_t *f, NSUInteger n) {
    return n == 10 && f[0] == 0x5A && f[1] == 0xA5 && f[2] == 3 && f[3] == 1
        && f[4] == 0x3E && f[5] == 0x71 && f[6] == 0xF7 && f[7] == 2
        && f[8] <= 1 && f[9] == 25;
}


// ---- MD5 ----
static const uint32_t kMd5K[64] = {
 0xd76aa478,0xe8c7b756,0x242070db,0xc1bdceee,0xf57c0faf,0x4787c62a,0xa8304613,0xfd469501,
 0x698098d8,0x8b44f7af,0xffff5bb1,0x895cd7be,0x6b901122,0xfd987193,0xa679438e,0x49b40821,
 0xf61e2562,0xc040b340,0x265e5a51,0xe9b6c7aa,0xd62f105d,0x02441453,0xd8a1e681,0xe7d3fbc8,
 0x21e1cde6,0xc33707d6,0xf4d50d87,0x455a14ed,0xa9e3e905,0xfcefa3f8,0x676f02d9,0x8d2a4c8a,
 0xfffa3942,0x8771f681,0x6d9d6122,0xfde5380c,0xa4beea44,0x4bdecfa9,0xf6bb4b60,0xbebfbc70,
 0x289b7ec6,0xeaa127fa,0xd4ef3085,0x04881d05,0xd9d4d039,0xe6db99e5,0x1fa27cf8,0xc4ac5665,
 0xf4292244,0x432aff97,0xab9423a7,0xfc93a039,0x655b59c3,0x8f0ccc92,0xffeff47d,0x85845dd1,
 0x6fa87e4f,0xfe2ce6e0,0xa3014314,0x4e0811a1,0xf7537e82,0xbd3af235,0x2ad7d2bb,0xeb86d391 };
static const int kMd5S[64] = {
 7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,
 5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,
 4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,
 6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21 };
static uint32_t rol32b(uint32_t v, int n) { return (v << n) | (v >> (32 - n)); }
static void md5Block(uint32_t st[4], const uint8_t *p) {
    uint32_t m[16];
    for (int i = 0; i < 16; i++)
        m[i] = p[i*4] | (p[i*4+1] << 8) | (p[i*4+2] << 16) | ((uint32_t)p[i*4+3] << 24);
    uint32_t a=st[0], b=st[1], c=st[2], d=st[3];
    for (int i = 0; i < 64; i++) {
        uint32_t f; int g;
        if (i < 16) { f = (b & c) | (~b & d); g = i; }
        else if (i < 32) { f = (d & b) | (~d & c); g = (5*i + 1) & 15; }
        else if (i < 48) { f = b ^ c ^ d; g = (3*i + 5) & 15; }
        else { f = c ^ (b | ~d); g = (7*i) & 15; }
        uint32_t tmp = d; d = c; c = b;
        b = b + rol32b(a + f + kMd5K[i] + m[g], kMd5S[i]);
        a = tmp;
    }
    st[0]+=a; st[1]+=b; st[2]+=c; st[3]+=d;
}
static void md5(const uint8_t *data, size_t n, uint8_t out[16]) {
    uint32_t st[4] = {0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476};
    size_t orig = n;
    while (n >= 64) { md5Block(st, data); data += 64; n -= 64; }
    uint8_t buf[128]; memset(buf, 0, sizeof(buf));
    memcpy(buf, data, n); buf[n] = 0x80;
    size_t total = n < 56 ? 64 : 128;
    uint64_t bits = (uint64_t)orig * 8;
    for (int i = 0; i < 8; i++) buf[total-8+i] = (uint8_t)(bits >> (i*8));
    md5Block(st, buf);
    if (total == 128) md5Block(st, buf + 64);
    for (int i = 0; i < 4; i++)
        for (int j = 0; j < 4; j++) out[i*4+j] = (uint8_t)(st[i] >> (j*8));
}

// ---- SHA-256 ----
static const uint32_t kShaK[64] = {
 0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
 0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
 0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
 0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
 0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
 0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
 0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
 0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2 };
static uint32_t ror32(uint32_t v, int n) { return (v >> n) | (v << (32 - n)); }
static void sha256Block(uint32_t h[8], const uint8_t *p) {
    uint32_t w[64];
    for (int i = 0; i < 16; i++)
        w[i] = ((uint32_t)p[i*4] << 24) | (p[i*4+1] << 16) | (p[i*4+2] << 8) | p[i*4+3];
    for (int i = 16; i < 64; i++) {
        uint32_t s0 = ror32(w[i-15],7) ^ ror32(w[i-15],18) ^ (w[i-15] >> 3);
        uint32_t s1 = ror32(w[i-2],17) ^ ror32(w[i-2],19) ^ (w[i-2] >> 10);
        w[i] = w[i-16] + s0 + w[i-7] + s1;
    }
    uint32_t a=h[0],b=h[1],c=h[2],d=h[3],e=h[4],f=h[5],g=h[6],hh=h[7];
    for (int i = 0; i < 64; i++) {
        uint32_t S1 = ror32(e,6) ^ ror32(e,11) ^ ror32(e,25);
        uint32_t ch = (e & f) ^ (~e & g);
        uint32_t t1 = hh + S1 + ch + kShaK[i] + w[i];
        uint32_t S0 = ror32(a,2) ^ ror32(a,13) ^ ror32(a,22);
        uint32_t mj = (a & b) ^ (a & c) ^ (b & c);
        uint32_t t2 = S0 + mj;
        hh=g; g=f; f=e; e=d+t1; d=c; c=b; b=a; a=t1+t2;
    }
    h[0]+=a;h[1]+=b;h[2]+=c;h[3]+=d;h[4]+=e;h[5]+=f;h[6]+=g;h[7]+=hh;
}
static void sha256(const uint8_t *data, size_t n, uint8_t out[32]) {
    uint32_t h[8] = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19};
    size_t orig = n;
    while (n >= 64) { sha256Block(h, data); data += 64; n -= 64; }
    uint8_t buf[128]; memset(buf, 0, sizeof(buf));
    memcpy(buf, data, n); buf[n] = 0x80;
    size_t total = n < 56 ? 64 : 128;
    uint64_t bits = (uint64_t)orig * 8;
    for (int i = 0; i < 8; i++) buf[total-1-i] = (uint8_t)(bits >> (i*8));
    sha256Block(h, buf);
    if (total == 128) sha256Block(h, buf + 64);
    for (int i = 0; i < 8; i++)
        for (int j = 0; j < 4; j++) out[i*4+j] = (uint8_t)(h[i] >> (24 - j*8));
}
static NSString *hexString(const uint8_t *b, NSUInteger n) {
    NSMutableData *d = [NSMutableData data];
    const char *hex = "0123456789abcdef";
    for (NSUInteger i = 0; i < n; i++) {
        char c[2] = {hex[b[i] >> 4], hex[b[i] & 15]};
        [d appendBytes:c length:2];
    }
    char z = 0; [d appendBytes:&z length:1];
    return [NSString stringWithUTF8String:[d bytes]];
}

// ---- Board frame helpers (VehicleBleClient.buildBoardPlainFrame) ----
// send: 5A A5 len 3E board cmd index data ; reply: 5A A5 len board 3E cmd arg data
static NSData *boardFrame(int board, int cmd, int index, const uint8_t *data, NSUInteger n) {
    NSMutableData *f = [NSMutableData data];
    uint8_t head[7] = {0x5A, 0xA5, (uint8_t)n, 0x3E, (uint8_t)board, (uint8_t)cmd, (uint8_t)index};
    [f appendBytes:head length:7];
    if (n) [f appendBytes:data length:n];
    return f;
}
static NSData *concatData(NSData *a, NSData *b) {
    NSMutableData *d = [NSMutableData dataWithData:a];
    [d appendData:b];
    return d;
}
static NSData *hexData(const uint8_t *b, NSUInteger n) { return [NSData dataWithBytes:b length:n]; }
static int32_t le32(const uint8_t *p) {
    return (int32_t)((uint32_t)p[0] | (p[1] << 8) | (p[2] << 16) | ((uint32_t)p[3] << 24));
}
static int16_t le16s(const uint8_t *p) { return (int16_t)(p[0] | (p[1] << 8)); }
static uint16_t le16u(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t iapCrc(const uint8_t *data, NSUInteger n) {
    uint32_t sum = 0;
    for (NSUInteger i = 0; i < n; i++) sum += data[i];
    return ~sum;
}

// ---- Lighting F1 (LightingProtocol.java) ----
typedef struct {
    int mode; int r, g, b; int r2, g2, b2; int hz;
} LightState;
static int packMode(int mode, int hz) { return mode | ((hz - 1) << 3); }
static BOOL packedValid(int p) {
    return !(p & 0x80) && (p & 7) <= 4 && ((p >> 3) & 15) + 1 <= 10;
}
static LightState lightDefault(int zone) {
    LightState s;
    if (zone == 0) { s.mode=2; s.r=255;s.g=105;s.b=180; s.r2=0;s.g2=215;s.b2=255; s.hz=4; }
    else { s.mode=0; s.r=135;s.g=206;s.b=250; s.r2=255;s.g2=79;s.b2=216; s.hz=4; }
    return s;
}
static NSData *lightingReadRequest(void) {
    static const uint8_t f[] = {0x5A,0xA5,0x00,0x3E,0x01,0x70,0xF1};
    return hexData(f, 7);
}
static NSData *lightingSetRequest(LightState park, LightState run) {
    uint8_t p[16];
    p[0] = 4;
    p[1] = packMode(park.mode, park.hz);
    p[2]=park.r; p[3]=park.g; p[4]=park.b; p[5]=park.r2; p[6]=park.g2; p[7]=park.b2;
    p[8] = packMode(run.mode, run.hz);
    p[9]=run.r; p[10]=run.g; p[11]=run.b; p[12]=run.r2; p[13]=run.g2; p[14]=run.b2;
    p[15] = 0xA5;
    return boardFrame(0x01, 0x70, 0xF1, p, 16);
}
static BOOL lightingIsReply(const uint8_t *f, NSUInteger n) {
    return n == 23 && f[0]==0x5A && f[1]==0xA5 && f[2]==16 && f[3]==0x01 && f[4]==0x3E
        && f[5]==0x71 && f[6]==0xF1 && f[7]==4 && packedValid(f[8]) && packedValid(f[15])
        && f[22]==0xA5;
}
static void lightingParse(const uint8_t *f, LightState *park, LightState *run) {
    park->mode = f[8] & 7; park->hz = ((f[8] >> 3) & 15) + 1;
    park->r=f[9]; park->g=f[10]; park->b=f[11]; park->r2=f[12]; park->g2=f[13]; park->b2=f[14];
    run->mode = f[15] & 7; run->hz = ((f[15] >> 3) & 15) + 1;
    run->r=f[16]; run->g=f[17]; run->b=f[18]; run->r2=f[19]; run->g2=f[20]; run->b2=f[21];
}

// ---- Power diagnostic F4 ----
static NSData *powerDiagRequest(void) {
    static const uint8_t f[] = {0x5A,0xA5,0x00,0x3E,0x01,0x70,0xF4};
    return hexData(f, 7);
}
static BOOL powerDiagIsReply(const uint8_t *f, NSUInteger n) {
    if (!(n == 20 && f[0]==0x5A && f[1]==0xA5 && f[2]==13 && f[3]==0x01 && f[4]==0x3E
        && f[5]==0x71 && f[6]==0xF4 && f[7]==1 && !(f[8] & ~7) && f[19]==0xA5)) return NO;
    if ((f[8] & 1) && !((f[8] & 2) && (f[8] & 4) && le16s(f+13) > 0)) return NO;
    return YES;
}

// ---- Power peak F5 ----
typedef struct {
    BOOL enabled; int threshold; int mode; int r,g,b; int r2,g2,b2; int hz;
    int flags; int raw; int peak; int percent; uint32_t tick;
} PeakSnap;
static NSData *peakReadRequest(void) {
    static const uint8_t f[] = {0x5A,0xA5,0x00,0x3E,0x01,0x70,0xF5};
    return hexData(f, 7);
}
static NSData *peakClearRequest(void) {
    uint8_t p[8] = {0,0,0,0,0,0,0,0};
    return boardFrame(0x01, 0x70, 0xF5, p, 8);
}
static NSData *peakSetRequest(PeakSnap *s) {
    uint8_t p[11];
    p[0]=3; p[1]=s->enabled?1:0; p[2]=(uint8_t)s->threshold;
    p[3]=(uint8_t)packMode(s->mode, s->hz);
    p[4]=s->r;p[5]=s->g;p[6]=s->b;p[7]=s->r2;p[8]=s->g2;p[9]=s->b2;p[10]=0xA5;
    return boardFrame(0x01, 0x70, 0xF5, p, 11);
}
static BOOL peakIsReply(const uint8_t *f, NSUInteger n) {
    if (!(n == 28 && f[0]==0x5A && f[1]==0xA5 && f[2]==21 && f[3]==0x01 && f[4]==0x3E
        && f[5]==0x71 && f[6]==0xF5 && f[7]==3 && f[8]<=1 && f[9]<=100
        && packedValid(f[10]) && !(f[17] & ~15) && f[22]<=100 && f[27]==0xA5)) return NO;
    BOOL enabled = f[8] == 1;
    int threshold = f[9], flags = f[17];
    int raw = le16s(f+18), peak = le16u(f+20), percent = f[22];
    uint32_t tick = (uint32_t)le32(f+23);
    if (((flags & 2) != 0) != (peak > 0)) return NO;
    if (peak > 32767) return NO;
    if (!(flags & 8) && (flags || raw || peak || percent || tick)) return NO;
    if (!(flags & 1) && raw != 0) return NO;
    if ((flags & 1) && raw > peak) return NO;
    int expectPercent = (raw > 0 && peak > 0 && (flags & 1)) ? raw * 100 / peak : 0;
    if (percent != expectPercent) return NO;
    BOOL met = enabled && (flags & 1) && raw > 0 && peak > 0 && raw * 100 > threshold * peak;
    if (((flags & 4) != 0) != met) return NO;
    return YES;
}
static void peakParse(const uint8_t *f, PeakSnap *s) {
    memset(s, 0, sizeof(*s));
    s->enabled = f[8] == 1; s->threshold = f[9];
    s->mode = f[10] & 7; s->hz = ((f[10] >> 3) & 15) + 1;
    s->r=f[11];s->g=f[12];s->b=f[13];s->r2=f[14];s->g2=f[15];s->b2=f[16];
    s->flags = f[17]; s->raw = le16s(f+18); s->peak = le16u(f+20);
    s->percent = f[22]; s->tick = (uint32_t)le32(f+23);
}

// ---- App ----
enum { AUTH_NONE = 0, AUTH_LOGIN, AUTH_PAIR };
typedef BOOL (^Matcher)(NSData *frame);
typedef void (^Done)(NSData *frame, NSString *error);
typedef void (^VoidBlock)(void);
extern void *_Block_copy(const void *b);
extern void _Block_release(const void *b);

static UIColor *rgb(int r, int g, int b) {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:1.0];
}
static UIColor *rgba(int r, int g, int b, double a) {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a];
}
static UIFont *fontNamed(NSString *name, CGFloat size, BOOL bold) {
    UIFont *f = [UIFont fontWithName:name size:size];
    if (f) return f;
    return bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size];
}
static UIFont *fontReg(CGFloat s) { return fontNamed(@"MiSans", s, NO); }
static UIFont *fontMed(CGFloat s) { return fontNamed(@"MiSans-Medium", s, NO); }
static UIFont *fontBold(CGFloat s) { return fontNamed(@"MiSans-Bold", s, YES); }
static UIColor *cText(void) { return rgb(20,24,31); }
static UIColor *cMuted(void) { return rgb(107,114,128); }
static UIColor *cAccent(void) { return rgb(14,159,138); }
static UIColor *cSurface(void) { return rgb(247,248,250); }

@interface MainVC : UIViewController {
    CBCentralManager *_central;
    CBPeripheral *_peripheral;
    CBCharacteristic *_tx;
    CBCharacteristic *_rx;
    NSString *_deviceName;
    NSString *_peripheralId;
    Enc2 _enc;
    int _counter;
    int _highestReceived;
    NSMutableData *_recvBuf;
    NSMutableArray *_writeQueue;
    // pending request
    Matcher _pendMatcher;
    Done _pendDone;
    NSTimer *_pendTimer;
    BOOL _pendInitial;
    BOOL _pendIgnoreMac;
    BOOL _pendDisconnectOnTimeout;
    BOOL _hasPending;
    // identity / auth
    BOOL _hasIdentity;
    BOOL _savedKey;
    NSData *_authParam;
    NSData *_serialBytes;
    NSString *_serial;
    int _authMode;
    NSData *_pairSecret;
    int _pairAuthSent;
    BOOL _authenticated;
    BOOL _busy;
    BOOL _otaBusy;
    BOOL _scanning;
    BOOL _unfiltered;
    NSMutableArray *_hits;
    BOOL _intentionalDisconnect;
    NSString *_disconnectReason;
    // UI
    UILabel *_statusView;
    UILabel *_deviceView;
    UILabel *_deviceMeta;
    UILabel *_pillView;
    UILabel *_logView;
    UILabel *_progressLabel;
    UILabel *_progressDetail;
    UIView *_progressTrack;
    UIView *_progressFill;
    UIView *_progressGroup;
    NSMutableDictionary *_buttons;
    CGFloat _contentW;
    // lighting
    LightState _park, _run;
    BOOL _hasLighting;
    UIView *_lightOverlay;
    int _editZone;
    LightState _edit;
    int _colorTarget;
    UILabel *_lightTitle;
    UILabel *_hzLabel;
    UISlider *_hzSlider;
    NSMutableArray *_modeButtons;
    UILabel *_colorHexLabel;
    UISlider *_rSlider, *_gSlider, *_bSlider;
    UIView *_colorPreview;
    UIButton *_color1Tab, *_color2Tab, *_powerEntryBtn;
    UILabel *_lightStatus;
    // diagnostic
    UIView *_diagOverlay;
    UILabel *_diagRaw, *_diagDetail, *_diagStatus;
    UIButton *_diagToggleBtn;
    BOOL _diagRunning, _diagInFlight;
    int _diagFailures;
    // peak
    UIView *_peakOverlay;
    PeakSnap _peak;
    BOOL _peakRunning, _peakInFlight;
    int _peakFailures;
    UILabel *_peakPercent, *_peakState, *_peakReadings, *_peakMsg, *_peakThreshLabel, *_peakHzLabel;
    UIButton *_peakEnableBtn;
    UISlider *_peakThreshSlider, *_peakHzSlider;
    NSMutableArray *_peakModeButtons;
    int _peakColorTarget;
    UILabel *_peakColorHex;
    UISlider *_peakR, *_peakG, *_peakB;
    UIView *_peakPreview;
    UIButton *_peakColor1Tab, *_peakColor2Tab;
    // local files
    NSData *_localDis, *_localTft;
    NSString *_localDisName, *_localTftName;
    UILabel *_localInfo;
    int _pickTarget; // 0 DIS 1 TFT
    // OTA
    NSData *_otaData;
    int _otaBoard;
    NSString *_otaKind;
    NSMutableArray *_otaOffsets;
    NSMutableArray *_otaLens;
    int _otaCount, _otaIndex, _otaRetry;
    BOOL _otaNewProtocol;
    int _otaRespCount;
    BOOL _otaFast;
    double _otaStartAt;
    VoidBlock _otaDone;
    // wifi ota
    NSString *_wifiSsid, *_wifiPass, *_wifiIp;
    int _wifiPercent, _wifiIndex, _wifiCount;
    NSString *_wifiStage;
    NSString *_wifiError;
    BOOL _wifiFinished;
}
@end

@implementation MainVC

// ---------- UI helpers ----------
- (UILabel *)label:(NSString *)text size:(CGFloat)size color:(UIColor *)color bold:(BOOL)bold {
    UILabel *l = [[[UILabel alloc] initWithFrame:CGRectMake(0,0,10,10)] autorelease];
    [l setText:text];
    [l setFont:bold ? fontBold(size) : fontReg(size)];
    [l setTextColor:color];
    [l setNumberOfLines:0];
    return l;
}
- (UIView *)card:(CGRect)f color:(UIColor *)c radius:(CGFloat)r {
    UIView *v = [[[UIView alloc] initWithFrame:f] autorelease];
    [v setBackgroundColor:c];
    [[v layer] setCornerRadius:r];
    [[v layer] setMasksToBounds:YES];
    [v setAutoresizingMask:2];
    return v;
}
- (UIButton *)opButton:(NSString *)title key:(NSString *)key action:(SEL)action {
    UIButton *b = [UIButton buttonWithType:0];
    [b setTitle:title forState:0];
    [b setTitleColor:cText() forState:0];
    [[b titleLabel] setFont:fontMed(16)];
    [[b titleLabel] setNumberOfLines:2];
    [b setContentHorizontalAlignment:1];
    [b addTarget:self action:action forControlEvents:64];
    [b setAutoresizingMask:2];
    if (key) [_buttons setObject:b forKey:key];
    return b;
}
- (UIButton *)pillButton:(NSString *)title primary:(BOOL)primary action:(SEL)action {
    UIButton *b = [UIButton buttonWithType:0];
    [b setTitle:title forState:0];
    [b setTitleColor:primary ? [UIColor whiteColor] : cText() forState:0];
    [b setBackgroundColor:primary ? cAccent() : rgb(238,240,243)];
    [[b titleLabel] setFont:fontMed(16)];
    [[b layer] setCornerRadius:18];
    [[b layer] setMasksToBounds:YES];
    [b addTarget:self action:action forControlEvents:64];
    [b setAutoresizingMask:2];
    return b;
}
- (void)alert:(NSString *)title message:(NSString *)message actions:(NSArray *)actions {
    // actions: NSDictionary {title, style(NSNumber), block}
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title
        message:message preferredStyle:1];
    for (NSUInteger i = 0; i < [actions count]; i++) {
        NSDictionary *d = [actions objectAtIndex:i];
        VoidBlock blk = (VoidBlock)[d objectForKey:@"block"];
        UIAlertAction *act = [UIAlertAction actionWithTitle:[d objectForKey:@"title"]
            style:[[d objectForKey:@"style"] intValue]
            handler:^(UIAlertAction *x) { if (blk) blk(); }];
        [a addAction:act];
    }
    [self presentViewController:a animated:YES completion:nil];
}
- (NSDictionary *)act:(NSString *)title style:(int)style block:(VoidBlock)blk {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    [d setObject:title forKey:@"title"];
    [d setObject:[NSNumber numberWithInt:style] forKey:@"style"];
    if (blk) [d setObject:(id)_Block_copy(blk) forKey:@"block"];
    return d;
}
- (void)status:(NSString *)s {
    [_statusView setText:s];
    [self log:s];
}
- (void)log:(NSString *)s {
    NSString *cur = [_logView text] ? [_logView text] : @"";
    NSString *next = [cur length] ? [NSString stringWithFormat:@"%@\n%@", cur, s] : s;
    if ([next length] > 4000) next = [next substringFromIndex:[next length] - 4000];
    [_logView setText:next];
    CGRect f = [_logView frame];
    f.size.height = 220;
    [_logView setFrame:f];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _recvBuf = [[NSMutableData alloc] init];
    _hits = [[NSMutableArray alloc] init];
    _writeQueue = [[NSMutableArray alloc] init];
    _buttons = [[NSMutableDictionary alloc] init];
    _modeButtons = [[NSMutableArray alloc] init];
    _peakModeButtons = [[NSMutableArray alloc] init];
    _counter = 2;
    _highestReceived = -1;
    _park = lightDefault(0);
    _run = lightDefault(1);
    _central = [[CBCentralManager alloc] initWithDelegate:self queue:nil];

    UIView *root = [self view];
    [root setBackgroundColor:[UIColor whiteColor]];
    CGRect bounds = [root bounds];
    CGFloat W = bounds.size.width;
    _contentW = W - 44;
    CGFloat cw = _contentW;
    UIScrollView *scroll = [[[UIScrollView alloc] initWithFrame:bounds] autorelease];
    [scroll setAutoresizingMask:2 | 16];
    [scroll setShowsVerticalScrollIndicator:NO];
    [root addSubview:scroll];
    UIView *content = [[[UIView alloc] initWithFrame:CGRectMake(0,0,W,2400)] autorelease];
    [content setAutoresizingMask:2];
    [scroll addSubview:content];
    [scroll setContentSize:CGSizeMake(W, 2400)];
    CGFloat y = 60;

    UILabel *title = [self label:@"MzMix 2024" size:32 color:cText() bold:YES];
    [title setFrame:CGRectMake(22, y, cw - 110, 42)];
    [content addSubview:title];
    UILabel *ver = [self label:@"  v6.8.10  " size:14 color:cMuted() bold:NO];
    [ver setFrame:CGRectMake(W - 122, y + 8, 100, 30)];
    [ver setBackgroundColor:cSurface()];
    [[ver layer] setCornerRadius:15];
    [[ver layer] setMasksToBounds:YES];
    [ver setTextAlignment:1];
    [ver setAutoresizingMask:1];
    [content addSubview:ver];
    y += 52;
    UILabel *sub = [self label:@"自适应车辆固件修复 · 专属" size:15 color:cMuted() bold:NO];
    [sub setFrame:CGRectMake(22, y, cw, 22)];
    [content addSubview:sub];
    y += 36;

    // Connection card
    UIView *hero = [self card:CGRectMake(22, y, cw, 196) color:cSurface() radius:28];
    [content addSubview:hero];
    UILabel *heroSmall = [self label:@"MZMIX 2024 · 专属" size:14 color:cMuted() bold:YES];
    [heroSmall setFrame:CGRectMake(22, 18, 200, 20)];
    [hero addSubview:heroSmall];
    _pillView = [[self label:@"  未连接  " size:14 color:cMuted() bold:YES] retain];
    [_pillView setFrame:CGRectMake(cw - 122, 14, 100, 30)];
    [_pillView setBackgroundColor:rgb(238,240,243)];
    [[_pillView layer] setCornerRadius:15];
    [[_pillView layer] setMasksToBounds:YES];
    [_pillView setTextAlignment:1];
    [_pillView setAutoresizingMask:1];
    [hero addSubview:_pillView];
    _deviceView = [[self label:@"连接 MzMix 2024" size:22 color:cText() bold:YES] retain];
    [_deviceView setFrame:CGRectMake(22, 48, cw - 44, 30)];
    [hero addSubview:_deviceView];
    _deviceMeta = [[self label:@"蓝牙连接 · 认证 · 刷机" size:15 color:cMuted() bold:NO] retain];
    [_deviceMeta setFrame:CGRectMake(22, 82, cw - 44, 22)];
    [hero addSubview:_deviceMeta];
    UIButton *scanB = [self pillButton:@"扫描 MzMix 2024" primary:YES action:@selector(scanTapped:)];
    [scanB setFrame:CGRectMake(22, 122, (cw - 56) / 2, 52)];
    [hero addSubview:scanB];
    [_buttons setObject:scanB forKey:@"scan"];
    UIButton *pairB = [self pillButton:@"配对认证" primary:NO action:@selector(pairTapped:)];
    [pairB setFrame:CGRectMake(34 + (cw - 56) / 2, 122, (cw - 56) / 2, 52)];
    [hero addSubview:pairB];
    [_buttons setObject:pairB forKey:@"pair"];
    y += 196 + 14;

    UIView *util = [self card:CGRectMake(22, y, cw, 84) color:cSurface() radius:28];
    [content addSubview:util];
    UIButton *allB = [self pillButton:@"全部设备" primary:NO action:@selector(allScanTapped:)];
    [allB setFrame:CGRectMake(22, 16, (cw - 56) / 2, 52)];
    [util addSubview:allB];
    [_buttons setObject:allB forKey:@"allscan"];
    UIButton *discB = [self pillButton:@"断开连接" primary:NO action:@selector(disconnectTapped:)];
    [discB setFrame:CGRectMake(34 + (cw - 56) / 2, 16, (cw - 56) / 2, 52)];
    [discB setTitleColor:rgb(255,59,48) forState:0];
    [util addSubview:discB];
    [_buttons setObject:discB forKey:@"disconnect"];
    y += 84 + 24;

    // Lighting section
    y = [self section:content y:y title:@"灯光"];
    UIView *lights = [self card:CGRectMake(22, y, cw, 228) color:cSurface() radius:28];
    [content addSubview:lights];
    UIButton *b1 = [self opButton:@"P 档灯\n单色 · 闪烁 · 呼吸" key:@"plight" action:@selector(pLightTapped:)];
    [b1 setFrame:CGRectMake(22, 6, cw - 44, 70)];
    [lights addSubview:b1];
    UIButton *b2 = [self opButton:@"行车灯\n颜色与动画独立设置" key:@"rlight" action:@selector(rLightTapped:)];
    [b2 setFrame:CGRectMake(22, 79, cw - 44, 70)];
    [lights addSubview:b2];
    UIButton *b3 = [self opButton:@"功率诊断\n查看实时数据" key:@"diag" action:@selector(diagTapped:)];
    [b3 setFrame:CGRectMake(22, 152, cw - 44, 70)];
    [lights addSubview:b3];
    y += 228 + 12;
    UIView *dcCard = [self card:CGRectMake(22, y, cw, 82) color:cSurface() radius:28];
    [content addSubview:dcCard];
    UIButton *dcB = [self opButton:@"修复仪表25显示漏洞\n点击读取" key:@"displaycap" action:@selector(displayCapTapped:)];
    [dcB setFrame:CGRectMake(22, 6, cw - 44, 70)];
    [dcCard addSubview:dcB];
    y += 82 + 10;
    UILabel *hint = [self label:@"连接并认证后可调整灯光" size:14 color:cMuted() bold:NO];
    [hint setFrame:CGRectMake(38, y, cw - 32, 20)];
    [hint setTextAlignment:1];
    [content addSubview:hint];
    y += 36;

    // Firmware section
    y = [self section:content y:y title:@"固件"];
    UILabel *fwSub = [self label:@"MzMix 2024 专属固件，连接认证后选择要写入的版本" size:14 color:cMuted() bold:NO];
    [fwSub setFrame:CGRectMake(22, y, cw, 36)];
    [content addSubview:fwSub];
    y += 40;
    UIView *feat = [self card:CGRectMake(22, y, cw, 82) color:rgba(14,159,138,0.10) radius:28];
    [content addSubview:feat];
    UIButton *v13 = [self opButton:@"灯效固件 v13\nP 档与行车灯 · 可调爆闪" key:@"v13" action:@selector(v13Tapped:)];
    [v13 setFrame:CGRectMake(22, 6, cw - 44, 70)];
    [feat addSubview:v13];
    y += 82 + 16;

    y = [self section:content y:y title:@"原厂恢复"];
    UIView *stock = [self card:CGRectMake(22, y, cw, 154) color:cSurface() radius:28];
    [content addSubview:stock];
    UIButton *ds = [self opButton:@"DIS · MZMIX2024\n恢复原厂固件" key:@"disstock" action:@selector(disStockTapped:)];
    [ds setFrame:CGRectMake(22, 6, cw - 44, 70)];
    [stock addSubview:ds];
    UIButton *ts = [self opButton:@"TFT · 彩屏仪表\n恢复原厂固件 · v341" key:@"tftstock" action:@selector(tftStockTapped:)];
    [ts setFrame:CGRectMake(22, 79, cw - 44, 70)];
    [stock addSubview:ts];
    y += 154 + 16;

    y = [self section:content y:y title:@"其他固件"];
    UIView *adv = [self card:CGRectMake(22, y, cw, 154) color:cSurface() radius:28];
    [content addSubview:adv];
    UIButton *sp = [self opButton:@"DIS · MZMIX2024\n仅写入速度解锁" key:@"disspeed" action:@selector(disSpeedTapped:)];
    [sp setFrame:CGRectMake(22, 6, cw - 44, 70)];
    [adv addSubview:sp];
    UIButton *v17 = [self opButton:@"电压·电流·功率 v17\nTFT v341 面板" key:@"v17" action:@selector(v17Tapped:)];
    [v17 setFrame:CGRectMake(22, 79, cw - 44, 70)];
    [adv addSubview:v17];
    y += 154 + 16;

    y = [self section:content y:y title:@"本地文件"];
    UIView *local = [self card:CGRectMake(22, y, cw, 196) color:cSurface() radius:28];
    [content addSubview:local];
    _localInfo = [[self label:@"选择 .bin 文件" size:15 color:cMuted() bold:NO] retain];
    [_localInfo setFrame:CGRectMake(22, 14, cw - 44, 44)];
    [local addSubview:_localInfo];
    UIButton *selD = [self pillButton:@"选择 DIS" primary:NO action:@selector(selectDisTapped:)];
    [selD setFrame:CGRectMake(22, 66, (cw - 56) / 2, 52)];
    [local addSubview:selD];
    [_buttons setObject:selD forKey:@"seldis"];
    UIButton *wrD = [self pillButton:@"写入 DIS" primary:YES action:@selector(writeDisTapped:)];
    [wrD setFrame:CGRectMake(34 + (cw - 56) / 2, 66, (cw - 56) / 2, 52)];
    [local addSubview:wrD];
    [_buttons setObject:wrD forKey:@"wrdis"];
    UIButton *selT = [self pillButton:@"选择 TFT" primary:NO action:@selector(selectTftTapped:)];
    [selT setFrame:CGRectMake(22, 128, (cw - 56) / 2, 52)];
    [local addSubview:selT];
    [_buttons setObject:selT forKey:@"seltft"];
    UIButton *wrT = [self pillButton:@"写入 TFT" primary:YES action:@selector(writeTftTapped:)];
    [wrT setFrame:CGRectMake(34 + (cw - 56) / 2, 128, (cw - 56) / 2, 52)];
    [local addSubview:wrT];
    [_buttons setObject:wrT forKey:@"wrtft"];
    y += 196 + 16;

    // Status / progress / log
    y = [self section:content y:y title:@"状态"];
    UIView *stCard = [self card:CGRectMake(22, y, cw, 150) color:cSurface() radius:28];
    [content addSubview:stCard];
    _statusView = [[self label:@"等待连接车辆" size:16 color:cText() bold:NO] retain];
    [_statusView setFrame:CGRectMake(22, 16, cw - 44, 66)];
    [stCard addSubview:_statusView];
    _progressGroup = [[UIView alloc] initWithFrame:CGRectMake(22, 84, cw - 44, 54)];
    [_progressGroup setAutoresizingMask:2];
    [stCard addSubview:_progressGroup];
    _progressLabel = [[self label:@"" size:15 color:cText() bold:YES] retain];
    [_progressLabel setFrame:CGRectMake(0, 0, cw - 44, 20)];
    [_progressGroup addSubview:_progressLabel];
    _progressTrack = [[[UIView alloc] initWithFrame:CGRectMake(0, 26, cw - 44, 6)] autorelease];
    [_progressTrack setBackgroundColor:rgb(227,230,235)];
    [[_progressTrack layer] setCornerRadius:3];
    [[_progressTrack layer] setMasksToBounds:YES];
    [_progressTrack setAutoresizingMask:2];
    [_progressGroup addSubview:_progressTrack];
    _progressFill = [[[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 6)] autorelease];
    [_progressFill setBackgroundColor:cAccent()];
    [_progressGroup addSubview:_progressFill];
    _progressDetail = [[self label:@"" size:14 color:cMuted() bold:NO] retain];
    [_progressDetail setFrame:CGRectMake(0, 36, cw - 44, 18)];
    [_progressGroup addSubview:_progressDetail];
    [_progressGroup setHidden:YES];
    y += 150 + 16;

    y = [self section:content y:y title:@"运行记录"];
    UIView *logCard = [self card:CGRectMake(22, y, cw, 244) color:cSurface() radius:28];
    [content addSubview:logCard];
    _logView = [[self label:@"READY" size:14 color:cMuted() bold:NO] retain];
    [_logView setFrame:CGRectMake(22, 12, cw - 44, 220)];
    [logCard addSubview:_logView];
    y += 244 + 20;

    UILabel *disc = [self label:@"声明：本项目仅供个人使用与学习交流，不用于任何商业用途，本项目基于 EVWD1337 的开源源码修改，遵循原项目 MIT License，特此标注并感谢原作者，本项目为个人学习性质的修改，与车辆厂商无关，未获得车辆厂商的授权或认可，相关商标、品牌名称及固件的知识产权归车辆厂商及其各自权利人所有，如权利人认为存在侵权问题，请联系作者删除或整改，使用本项目产生的任何后果由使用者自行承担，刷写前请备份原厂固件，谨慎操作"
        size:14 color:rgb(168,168,176) bold:NO];
    [disc setFrame:CGRectMake(38, y, cw - 32, 170)];
    [content addSubview:disc];
    y += 190;
    [content setFrame:CGRectMake(0, 0, W, y + 40)];
    [scroll setContentSize:CGSizeMake(W, y + 40)];

    [self buildLightOverlay];
    [self buildDiagOverlay];
    [self buildPeakOverlay];
    [self refresh];
}
- (CGFloat)section:(UIView *)parent y:(CGFloat)y title:(NSString *)title {
    UIView *bar = [[[UIView alloc] initWithFrame:CGRectMake(22, y + 2, 3, 16)] autorelease];
    [bar setBackgroundColor:cAccent()];
    [parent addSubview:bar];
    UILabel *l = [self label:title size:15 color:cText() bold:YES];
    [l setFrame:CGRectMake(34, y, _contentW - 12, 22)];
    [parent addSubview:l];
    return y + 32;
}
- (void)setBtn:(NSString *)key enabled:(BOOL)en {
    UIButton *b = [_buttons objectForKey:key];
    if (!b) return;
    [b setEnabled:en];
    [b setAlpha:en ? 1.0 : 0.35];
}
- (void)refresh {
    BOOL connected = _peripheral != nil;
    BOOL idle = !_busy && !_otaBusy;
    [self setBtn:@"scan" enabled:!_scanning && idle && !connected];
    [self setBtn:@"allscan" enabled:!_scanning && idle && !connected];
    [self setBtn:@"pair" enabled:_hasIdentity && !_authenticated && idle];
    [self setBtn:@"disconnect" enabled:connected && !_otaBusy];
    BOOL ready = _authenticated && idle;
    [self setBtn:@"plight" enabled:ready];
    [self setBtn:@"rlight" enabled:ready];
    [self setBtn:@"diag" enabled:ready];
    [self setBtn:@"displaycap" enabled:ready];
    [self setBtn:@"v13" enabled:ready];
    [self setBtn:@"disstock" enabled:ready];
    [self setBtn:@"tftstock" enabled:ready];
    [self setBtn:@"disspeed" enabled:ready];
    [self setBtn:@"v17" enabled:ready];
    [self setBtn:@"seldis" enabled:idle];
    [self setBtn:@"seltft" enabled:idle];
    [self setBtn:@"wrdis" enabled:ready && _localDis != nil];
    [self setBtn:@"wrtft" enabled:ready && _localTft != nil];
    if (_authenticated) {
        [_pillView setText:@"  已认证  "];
        [_pillView setBackgroundColor:rgb(224,242,238)];
        [_pillView setTextColor:cAccent()];
    } else if (connected) {
        [_pillView setText:@"  连接中  "];
        [_pillView setBackgroundColor:rgb(238,240,243)];
        [_pillView setTextColor:cMuted()];
    } else {
        [_pillView setText:@"  未连接  "];
        [_pillView setBackgroundColor:rgb(238,240,243)];
        [_pillView setTextColor:cMuted()];
    }
}

// ---------- Pending request machinery ----------
- (void)clearPending {
    _hasPending = NO;
    _pendInitial = NO;
    _pendIgnoreMac = NO;
    if (_pendMatcher) { _Block_release(_pendMatcher); _pendMatcher = nil; }
    if (_pendDone) { _Block_release(_pendDone); _pendDone = nil; }
    if (_pendTimer) { [_pendTimer invalidate]; [_pendTimer release]; _pendTimer = nil; }
}
- (BOOL)beginPending:(Matcher)m initial:(BOOL)initial ignoreMac:(BOOL)ignoreMac
    disconnectOnTimeout:(BOOL)disc timeout:(double)seconds done:(Done)done {
    if (_hasPending) return NO;
    _hasPending = YES;
    _pendInitial = initial;
    _pendIgnoreMac = ignoreMac;
    _pendDisconnectOnTimeout = disc;
    _pendMatcher = (Matcher)_Block_copy(m);
    _pendDone = (Done)_Block_copy(done);
    [_pendTimer release];
    _pendTimer = [[NSTimer scheduledTimerWithTimeInterval:seconds target:self
        selector:@selector(pendingTimedOut:) userInfo:nil repeats:NO] retain];
    return YES;
}
- (void)pendingTimedOut:(NSTimer *)timer {
    if (!_hasPending) return;
    Done done = _pendDone; _pendDone = nil;
    BOOL disc = _pendDisconnectOnTimeout;
    [self clearPending];
    if (disc) [self disconnectWithReason:@"车辆响应超时，已断开连接"];
    if (done) { done(nil, @"车辆响应超时"); _Block_release(done); }
}
- (int)nextCounter {
    int v = _counter++;
    return v > 0xFFFF ? -1 : v;
}
- (void)flushWriteQueue {
    if (!_peripheral || !_tx) return;
    NSInteger type = ([_tx properties] & 4) ? 1 : 0;
    while ([_writeQueue count] > 0) {
        if (type == 1 && ![_peripheral canSendWriteWithoutResponse]) return;
        NSData *d = [[_writeQueue objectAtIndex:0] retain];
        [_writeQueue removeObjectAtIndex:0];
        [_peripheral writeValue:d forCharacteristic:_tx type:type];
        [d release];
        if (type == 0) return; // with-response: one at a time, didWrite flushes next
    }
}
- (void)peripheralIsReadyToSendWriteWithoutResponse:(CBPeripheral *)peripheral {
    [self flushWriteQueue];
}
- (void)peripheral:(CBPeripheral *)peripheral didWriteValueForCharacteristic:(CBCharacteristic *)c
             error:(NSError *)error {
    [self flushWriteQueue];
}
- (BOOL)writeWire:(NSData *)wire {
    if (!_peripheral || !_tx || !wire) return NO;
    NSInteger type = ([_tx properties] & 4) ? 1 : 0;
    NSUInteger maxLen = [_peripheral maximumWriteValueLengthForType:type];
    if (maxLen == 0) maxLen = 20;
    NSUInteger off = 0;
    while (off < [wire length]) {
        NSUInteger n = [wire length] - off < maxLen ? [wire length] - off : maxLen;
        [_writeQueue addObject:[wire subdataWithRange:NSMakeRange(off, n)]];
        off += n;
    }
    [self flushWriteQueue];
    return YES;
}
- (BOOL)sendInitial:(const uint8_t *)plain length:(NSUInteger)n {
    return [self writeWire:enc2EncryptInitial(&_enc, plain, n)];
}
- (BOOL)sendEncrypted:(NSData *)plain {
    int ctr = [self nextCounter];
    if (ctr < 0) return NO;
    return [self writeWire:enc2EncryptFrame(&_enc, ctr, [plain bytes], [plain length])];
}
// Generic encrypted request with matcher; done(frame,nil) or done(nil,error)
- (void)request:(NSData *)plain matcher:(Matcher)m timeout:(double)t
    disconnectOnTimeout:(BOOL)disc done:(Done)done {
    if (!_peripheral) { done(nil, @"未连接车辆"); return; }
    if (![self beginPending:m initial:NO ignoreMac:NO disconnectOnTimeout:disc timeout:t done:done]) {
        done(nil, @"上一条 BLE 请求尚未完成");
        return;
    }
    if (![self sendEncrypted:plain]) {
        Done d = _pendDone; _pendDone = nil;
        [self clearPending];
        if (d) { d(nil, @"发送请求失败"); _Block_release(d); }
    }
}
- (void)peripheral:(CBPeripheral *)peripheral didUpdateValueForCharacteristic:(CBCharacteristic *)c
             error:(NSError *)error {
    if (peripheral != _peripheral || c != _rx || error) return;
    NSData *value = [c value];
    if (!value) return;
    [_recvBuf appendData:value];
    while (YES) {
        const uint8_t *all = [_recvBuf bytes];
        NSUInteger len = [_recvBuf length];
        NSUInteger offset = 0;
        BOOL progressed = NO;
        while (len - offset >= 3) {
            if (all[offset] != 0x5A || all[offset+1] != 0xA5) { offset++; continue; }
            NSUInteger wireLen = (NSUInteger)all[offset+2] + 13;
            if (len - offset < wireLen) break;
            NSData *wire = [NSData dataWithBytes:all+offset length:wireLen];
            offset += wireLen;
            progressed = YES;
            NSData *rest = [NSData dataWithBytes:all+offset length:len-offset];
            [_recvBuf setLength:0];
            [_recvBuf appendData:rest];
            [self dispatchWire:wire];
            break;
        }
        if (!progressed) {
            if (offset > 0 && offset <= len) {
                NSData *rest = [NSData dataWithBytes:all+offset length:len-offset];
                [_recvBuf setLength:0];
                [_recvBuf appendData:rest];
            }
            break;
        }
    }
}
- (void)dispatchWire:(NSData *)wire {
    if (!_hasPending) return;
    const uint8_t *w = [wire bytes];
    NSUInteger wn = [wire length];
    NSData *plainData = nil;
    if (_pendInitial) {
        plainData = enc2DecryptInitial(&_enc, w, wn);
        if (!plainData) { [self failPending:@"处理车辆通知失败"]; return; }
    } else {
        int counter = 0; BOOL valid = NO;
        plainData = enc2DecryptFrame(&_enc, w, wn, &counter, &valid);
        if (!plainData) { [self failPending:@"处理车辆通知失败"]; return; }
        if (!valid) {
            if (_pendIgnoreMac) return;
            [self failPending:@"车辆响应 MAC 校验失败"];
            return;
        }
        if (counter <= _highestReceived) return;
        _highestReceived = counter;
        if (counter + 1 > _counter) _counter = counter + 1;
    }
    const uint8_t *f = [plainData bytes];
    NSUInteger n = [plainData length];
    if (n < 7 || n != (NSUInteger)f[2] + 7) {
        [self failPending:@"车辆响应长度字段不一致"];
        return;
    }
    if (_pendMatcher && _pendMatcher(plainData)) {
        Done done = _pendDone; _pendDone = nil;
        [self clearPending];
        if (done) { done(plainData, nil); _Block_release(done); }
        return;
    }
    // interim: pairing waiting for vehicle button
    if (n >= 7 && f[3] == 0x04 && f[5] == 0x5C && f[6] == 0)
        [self status:@"请在车辆按键上确认配对，最多等待 60 秒…"];
}
- (void)failPending:(NSString *)message {
    Done done = _pendDone; _pendDone = nil;
    [self clearPending];
    [self disconnectWithReason:message];
    if (done) { done(nil, message); _Block_release(done); }
}

// ---------- Scan / connect ----------
- (void)scanTapped:(id)sender { _unfiltered = NO; [self startScan]; }
- (void)allScanTapped:(id)sender { _unfiltered = YES; [self startScan]; }
- (void)startScan {
    if ([_central state] != 5) {
        [self status:@"蓝牙未开启，无法搜索车辆"];
        return;
    }
    if (_scanning) { [self status:@"扫描正在进行，请等待本次扫描结束"]; return; }
    [_hits removeAllObjects];
    _scanning = YES;
    [self refresh];
    [self status:_unfiltered ? @"无过滤扫描中：正在收集全部 BLE 广播…"
                             : @"扫描中，请让车辆仪表保持通电…"];
    [_central scanForPeripheralsWithServices:nil options:nil];
    [self performSelector:@selector(finishScan) withObject:nil afterDelay:8.0];
}
static BOOL isVehicleName(NSString *name) {
    if (!name) return NO;
    const char *s = [name UTF8String];
    if (!s) return NO;
    while (*s == ' ' || *s == '\t') s++;
    size_t n = strlen(s);
    while (n > 0 && (s[n-1] == ' ' || s[n-1] == '\t')) n--;
    if (n >= 6 && memcmp(s, "NBNavi", 6) == 0) return NO;
    if (n != 14 || memcmp(s, "0W", 2) != 0) return NO;
    for (int i = 2; i < 14; i++) {
        char c = s[i];
        if (!((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9'))) return NO;
    }
    return YES;
}
- (void)centralManagerDidUpdateState:(CBCentralManager *)central {
    if ([central state] != 5 && _scanning) {
        _scanning = NO;
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(finishScan) object:nil];
        [_central stopScan];
        [self status:@"蓝牙不可用，请开启蓝牙后重试"];
        [self refresh];
    }
}
- (void)centralManager:(CBCentralManager *)central didDiscoverPeripheral:(CBPeripheral *)peripheral
     advertisementData:(NSDictionary *)adv RSSI:(NSNumber *)rssi {
    NSString *name = [adv objectForKey:CBAdvertisementDataLocalNameKey];
    if (!name) name = [peripheral name];
    if (!_unfiltered && !isVehicleName(name)) return;
    if (!name) name = @"(无名称)";
    NSString *pid = [[peripheral identifier] UUIDString];
    for (NSUInteger i = 0; i < [_hits count]; i++) {
        NSMutableDictionary *hit = [_hits objectAtIndex:i];
        if ([[hit objectForKey:@"id"] isEqualToString:pid]) {
            if ([rssi intValue] > [[hit objectForKey:@"rssi"] intValue])
                [hit setObject:rssi forKey:@"rssi"];
            return;
        }
    }
    NSMutableDictionary *hit = [NSMutableDictionary dictionary];
    [hit setObject:peripheral forKey:@"peripheral"];
    [hit setObject:name forKey:@"name"];
    [hit setObject:rssi forKey:@"rssi"];
    [hit setObject:pid forKey:@"id"];
    [_hits addObject:hit];
}
- (void)finishScan {
    if (!_scanning) return;
    _scanning = NO;
    [_central stopScan];
    [self refresh];
    if ([_hits count] == 0) {
        [self status:_unfiltered ? @"无过滤扫描未发现任何 BLE 广播，请确认距离和蓝牙状态"
                                 : @"未发现车辆主蓝牙，请靠近车辆重试"];
        return;
    }
    for (NSUInteger i = 0; i < [_hits count]; i++)
        for (NSUInteger j = i + 1; j < [_hits count]; j++) {
            int ri = [[[_hits objectAtIndex:i] objectForKey:@"rssi"] intValue];
            int rj = [[[_hits objectAtIndex:j] objectForKey:@"rssi"] intValue];
            if (rj > ri) {
                id tmp = [[_hits objectAtIndex:i] retain];
                [_hits removeObjectAtIndex:i];
                [_hits insertObject:[_hits objectAtIndex:j-1] atIndex:i];
                [_hits removeObjectAtIndex:j];
                [_hits insertObject:tmp atIndex:j];
                [tmp release];
            }
        }
    if (!_unfiltered && [_hits count] == 1) {
        [self status:@"找到车辆，正在连接…"];
        [self connectHit:[_hits objectAtIndex:0]];
        return;
    }
    UIAlertController *sheet = [UIAlertController
        alertControllerWithTitle:_unfiltered ? @"选择 BLE 设备（无过滤）" : @"选择 MzMix 2024"
        message:nil preferredStyle:0];
    for (NSUInteger i = 0; i < [_hits count]; i++) {
        NSDictionary *hit = [_hits objectAtIndex:i];
        NSString *label = [NSString stringWithFormat:@"%@  %d dBm",
            [hit objectForKey:@"name"], [[hit objectForKey:@"rssi"] intValue]];
        UIAlertAction *act = [UIAlertAction actionWithTitle:label style:0
            handler:^(UIAlertAction *a) { [self connectHit:hit]; }];
        [sheet addAction:act];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"取消" style:1 handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}
- (void)connectHit:(NSDictionary *)hit {
    _hasIdentity = NO;
    _authenticated = NO;
    [_deviceName release]; _deviceName = [[hit objectForKey:@"name"] retain];
    [_peripheralId release]; _peripheralId = [[hit objectForKey:@"id"] retain];
    [_peripheral release]; _peripheral = [[hit objectForKey:@"peripheral"] retain];
    [_deviceView setText:@"MzMix 2024"];
    [_deviceMeta setText:[NSString stringWithFormat:@"%@ · 正在连接", _deviceName]];
    [self status:[NSString stringWithFormat:@"正在连接 %@…", _deviceName]];
    [self refresh];
    [_peripheral setDelegate:self];
    [_central connectPeripheral:_peripheral options:nil];
}
- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral {
    if (peripheral != _peripheral) return;
    [_deviceMeta setText:@"BLE 已连接 · 正在读取车辆身份"];
    [self status:@"蓝牙通道已连接，正在识别车辆…"];
    [self refresh];
    [_peripheral discoverServices:nil];
}
- (void)centralManager:(CBCentralManager *)central didFailToConnectPeripheral:(CBPeripheral *)peripheral
                 error:(NSError *)error {
    if (peripheral != _peripheral) return;
    [self handleDisconnected:@"蓝牙连接失败，请重试"];
}
- (void)centralManager:(CBCentralManager *)central didDisconnectPeripheral:(CBPeripheral *)peripheral
                 error:(NSError *)error {
    if (peripheral != _peripheral) return;
    NSString *reason = _intentionalDisconnect && _disconnectReason
        ? _disconnectReason : @"车辆蓝牙已断开";
    _intentionalDisconnect = NO;
    [self handleDisconnected:reason];
}
- (void)handleDisconnected:(NSString *)reason {
    Done done = _pendDone; _pendDone = nil;
    [self clearPending];
    _authenticated = NO;
    _busy = NO;
    _otaBusy = NO;
    _hasIdentity = NO;
    _authMode = AUTH_NONE;
    _diagRunning = NO;
    _peakRunning = NO;
    [_tx release]; _tx = nil;
    [_rx release]; _rx = nil;
    [_peripheral release]; _peripheral = nil;
    [_recvBuf setLength:0];
    [_writeQueue removeAllObjects];
    [_deviceView setText:@"连接 MzMix 2024"];
    [_deviceMeta setText:@"蓝牙连接 · 认证 · 刷机"];
    [_progressGroup setHidden:YES];
    [self status:reason];
    [self refresh];
    if (done) { done(nil, reason); _Block_release(done); }
}
- (void)disconnectWithReason:(NSString *)reason {
    _intentionalDisconnect = YES;
    [_disconnectReason release]; _disconnectReason = [reason retain];
    if (_peripheral) {
        [_central cancelPeripheralConnection:_peripheral];
        if ([_peripheral state] == 0) {
            _intentionalDisconnect = NO;
            [self handleDisconnected:reason];
        }
    } else {
        _intentionalDisconnect = NO;
        [self handleDisconnected:reason];
    }
}
- (void)disconnectTapped:(id)sender {
    if (_otaBusy) return;
    [self disconnectWithReason:@"已断开车辆连接"];
}

// ---------- GATT discovery ----------
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(NSError *)error {
    if (peripheral != _peripheral) return;
    if (error) { [self disconnectWithReason:@"服务发现失败"]; return; }
    CBService *nordic = nil, *vehicle = nil;
    NSArray *services = [peripheral services];
    for (NSUInteger i = 0; i < [services count]; i++) {
        CBService *s = [services objectAtIndex:i];
        NSString *u = [[[s UUID] UUIDString] uppercaseString];
        if ([u isEqualToString:@"6E400001-B5A3-F393-E0A9-E50E24DCCA9E"]) nordic = s;
        else if ([u isEqualToString:@"6E400001-0000-0000-006E-696E65626F74"]) vehicle = s;
    }
    CBService *chosen = nordic ? nordic : vehicle;
    if (!chosen) {
        [self disconnectWithReason:@"该设备没有预期的车辆 GATT 服务，可能是选错 BLE 设备，未发送握手"];
        return;
    }
    [peripheral discoverCharacteristics:nil forService:chosen];
}
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverCharacteristicsForService:(CBService *)service
             error:(NSError *)error {
    if (peripheral != _peripheral) return;
    if (error) { [self disconnectWithReason:@"特征发现失败"]; return; }
    NSString *su = [[[service UUID] UUIDString] uppercaseString];
    BOOL isNordic = [su isEqualToString:@"6E400001-B5A3-F393-E0A9-E50E24DCCA9E"];
    NSString *txUuid = isNordic ? @"6E400002-B5A3-F393-E0A9-E50E24DCCA9E"
                                : @"6E400002-0000-0000-006E-696E65626F74";
    NSString *rxUuid = isNordic ? @"6E400003-B5A3-F393-E0A9-E50E24DCCA9E"
                                : @"6E400003-0000-0000-006E-696E65626F74";
    NSArray *chars = [service characteristics];
    for (NSUInteger i = 0; i < [chars count]; i++) {
        CBCharacteristic *c = [chars objectAtIndex:i];
        NSString *u = [[[c UUID] UUIDString] uppercaseString];
        if ([u isEqualToString:txUuid]) { [_tx release]; _tx = [c retain]; }
        else if ([u isEqualToString:rxUuid]) { [_rx release]; _rx = [c retain]; }
    }
    if (!_tx || !_rx) {
        [self disconnectWithReason:@"车辆 GATT 服务存在，但没有预期的写入/通知特征"];
        return;
    }
    [peripheral setNotifyValue:YES forCharacteristic:_rx];
}
- (void)peripheral:(CBPeripheral *)peripheral didUpdateNotificationStateForCharacteristic:(CBCharacteristic *)c
             error:(NSError *)error {
    if (peripheral != _peripheral || c != _rx) return;
    if (error) { [self disconnectWithReason:@"启用车辆通知失败"]; return; }
    [self startHandshake];
}

// ---------- Handshake / pair / login ----------
- (void)startHandshake {
    if (!_deviceName || [_deviceName length] == 0) {
        [self disconnectWithReason:@"蓝牙广播名称不可用，无法派生初始密钥"];
        return;
    }
    enc2Init(&_enc, [_deviceName UTF8String]);
    _counter = 2;
    _highestReceived = -1;
    [_recvBuf setLength:0];
    BOOL ok = [self beginPending:^BOOL(NSData *frame) {
            const uint8_t *f = [frame bytes];
            return [frame length] >= 37 && f[3] == 0x04 && f[5] == 0x5B;
        } initial:YES ignoreMac:NO disconnectOnTimeout:YES timeout:6.0
        done:^(NSData *frame, NSString *error) {
            if (error) { [self status:error]; [self refresh]; return; }
            [self onIdentityFrame:[frame bytes] length:[frame length]];
        }];
    if (!ok) { [self disconnectWithReason:@"上一条 BLE 请求尚未完成"]; return; }
    static const uint8_t precomm[] = {0x5A,0xA5,0x00,0x3E,0x04,0x5B,0x00};
    if (![self sendInitial:precomm length:7]) {
        Done d = _pendDone; _pendDone = nil;
        [self clearPending];
        [self disconnectWithReason:@"发送车辆识别请求失败"];
        if (d) _Block_release(d);
    }
}
- (void)onIdentityFrame:(const uint8_t *)f length:(NSUInteger)n {
    _savedKey = f[6] != 0;
    [_authParam release]; _authParam = [[NSData dataWithBytes:f+7 length:16] retain];
    [_serialBytes release]; _serialBytes = [[NSData dataWithBytes:f+23 length:14] retain];
    char buf[15]; int bi = 0;
    for (int i = 0; i < 14; i++) {
        char c = (char)f[23+i];
        if (c == '\0') continue;
        if (c >= 'a' && c <= 'z') c -= 32;
        buf[bi++] = c;
    }
    buf[bi] = '\0';
    char *s = buf; while (*s == ' ') s++;
    size_t sn = strlen(s); while (sn > 0 && s[sn-1] == ' ') s[--sn] = '\0';
    BOOL valid = sn == 14;
    for (size_t i = 0; valid && i < sn; i++) {
        char c = s[i];
        if (!((c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9'))) valid = NO;
    }
    if (!valid) { [self disconnectWithReason:@"车辆未返回有效的 14 字节序列号"]; return; }
    [_serial release]; _serial = [[NSString stringWithUTF8String:s] retain];
    if (![_serial hasPrefix:@"0WDA"]) {
        [self disconnectWithReason:@"该车辆不是 Mzmix2024，已拒绝连接"];
        return;
    }
    _hasIdentity = YES;
    [_deviceMeta setText:[NSString stringWithFormat:@"SN ****%@ · 已连接",
        [_serial substringFromIndex:[_serial length] - 4]]];
    NSData *key = [self loadKey];
    if (_savedKey && key) {
        _busy = YES; [self refresh];
        [self status:@"正在用本机保存的密钥认证…"];
        [self loginWithKey:key];
    } else {
        [self status:@"请点击“配对认证”完成连接"];
        [self refresh];
    }
}
- (NSString *)keyDefaultsKey {
    return [NSString stringWithFormat:@"pairing_key_%@", _serial ? _serial : @"device"];
}
- (NSData *)loadKey {
    id v = [[NSUserDefaults standardUserDefaults] objectForKey:[self keyDefaultsKey]];
    if (v && [v isKindOfClass:[NSData class]] && [(NSData *)v length] == 16) return v;
    return nil;
}
- (void)saveKey:(NSData *)key {
    NSUserDefaults *defs = [NSUserDefaults standardUserDefaults];
    [defs setObject:key forKey:[self keyDefaultsKey]];
    [defs synchronize];
}
- (void)loginWithKey:(NSData *)key {
    if (!_savedKey) {
        _busy = NO;
        [self status:@"车辆没有已保存的 BLE 密码，请先临时配对"];
        [self refresh];
        return;
    }
    _authMode = AUTH_LOGIN;
    enc2Establish(&_enc, [key bytes], [_authParam bytes]);
    _counter = 2;
    _highestReceived = -1;
    [self authenticate];
}
- (void)authenticate {
    BOOL ok = [self beginPending:^BOOL(NSData *frame) {
            const uint8_t *f = [frame bytes];
            return [frame length] >= 7 && f[3] == 0x04 && f[5] == 0x5D;
        } initial:NO ignoreMac:YES disconnectOnTimeout:YES timeout:6.0
        done:^(NSData *frame, NSString *error) {
            _busy = NO;
            if (error) {
                if (_authMode == AUTH_PAIR) [self status:@"配对失败：车辆响应超时"];
                else [self status:@"自动认证失败，请点“配对认证”"];
                _authMode = AUTH_NONE;
                [self refresh];
                return;
            }
            const uint8_t *f = [frame bytes];
            if (f[6] != 1) {
                if (_authMode == AUTH_PAIR) [self status:@"配对失败：车辆拒绝认证"];
                else [self status:@"自动认证失败，请点“配对认证”"];
                _authMode = AUTH_NONE;
                [self refresh];
                return;
            }
            if (_authMode == AUTH_PAIR && _pairSecret) {
                [self saveKey:[_pairSecret subdataWithRange:NSMakeRange(0, 16)]];
                [self status:@"配对及认证成功"];
            }
            [self onAuthenticated];
        }];
    if (!ok) {
        _busy = NO;
        [self status:@"上一条 BLE 请求尚未完成"];
        [self refresh];
        return;
    }
    static const uint8_t head[] = {0x5A,0xA5,0x0E,0x3E,0x04,0x5D,0x00};
    NSData *frame = concatData(hexData(head, 7), _serialBytes);
    if (![self sendEncrypted:frame]) {
        Done d = _pendDone; _pendDone = nil;
        [self clearPending];
        _busy = NO;
        [self status:@"发送认证请求失败"];
        [self refresh];
        if (d) _Block_release(d);
    }
}
- (void)onAuthenticated {
    _authenticated = YES;
    _busy = NO;
    _authMode = AUTH_NONE;
    [_deviceMeta setText:[NSString stringWithFormat:@"SN ****%@ · BLE 已认证",
        [_serial substringFromIndex:[_serial length] - 4]]];
    [self status:@"认证成功，已就绪"];
    [self refresh];
}
- (void)pairTapped:(id)sender {
    if (!_hasIdentity) { [self status:@"尚未读取到车辆身份"]; return; }
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"开始配对" style:0 block:^{ [self doPair]; }]];
    [self alert:@"确认临时配对" message:@"配对会更新连接密钥，请在 60 秒内按下车辆按键确认" actions:acts];
}
- (void)doPair {
    if (!_hasIdentity || _busy) return;
    _busy = YES;
    _authMode = AUTH_PAIR;
    [self refresh];
    [self status:@"正在配对，请按车辆按键确认…"];
    uint8_t secret[32];
    arc4random_buf(secret, 32);
    [_pairSecret release];
    _pairSecret = [[NSData dataWithBytes:secret length:32] retain];
    enc2Establish(&_enc, secret, [_authParam bytes]);
    _counter = 2;
    _highestReceived = -1;
    _pairAuthSent = 0;
    [self sendPairAuthStep];
}
- (void)sendPairAuthStep {
    if (_authMode != AUTH_PAIR || !_peripheral) return;
    if (_pairAuthSent >= 3) { [self sendPairingRequest]; return; }
    static const uint8_t head[] = {0x5A,0xA5,0x0E,0x3E,0x04,0x5D,0x00};
    NSData *frame = concatData(hexData(head, 7), _serialBytes);
    if (![self sendEncrypted:frame]) {
        _busy = NO; _authMode = AUTH_NONE;
        [self status:@"配对失败：发送认证帧失败"];
        [self refresh];
        return;
    }
    _pairAuthSent++;
    [self performSelector:@selector(sendPairAuthStep) withObject:nil afterDelay:0.51];
}
- (void)sendPairingRequest {
    enc2EstablishPairing(&_enc, [_authParam bytes]);
    [_recvBuf setLength:0];
    _highestReceived = -1;
    BOOL ok = [self beginPending:^BOOL(NSData *frame) {
            const uint8_t *f = [frame bytes];
            return [frame length] >= 7 && f[3] == 0x04 && f[5] == 0x5C && f[6] != 0;
        } initial:NO ignoreMac:YES disconnectOnTimeout:YES timeout:60.0
        done:^(NSData *frame, NSString *error) {
            if (error) {
                _busy = NO; _authMode = AUTH_NONE;
                [self status:@"配对失败：车辆响应超时"];
                [self refresh];
                return;
            }
            const uint8_t *f = [frame bytes];
            if (f[6] != 1) {
                _busy = NO; _authMode = AUTH_NONE;
                [self status:@"配对失败：车辆拒绝临时配对"];
                [self refresh];
                return;
            }
            enc2Establish(&_enc, [_pairSecret bytes], [_authParam bytes]);
            [_recvBuf setLength:0];
            [self authenticate];
        }];
    if (!ok) {
        _busy = NO; _authMode = AUTH_NONE;
        [self status:@"配对失败：上一条 BLE 请求尚未完成"];
        [self refresh];
        return;
    }
    static const uint8_t head[] = {0x5A,0xA5,0x20,0x3E,0x04,0x5C,0x00};
    NSData *frame = concatData(hexData(head, 7), _pairSecret);
    if (![self sendEncrypted:frame]) {
        Done d = _pendDone; _pendDone = nil;
        [self clearPending];
        _busy = NO; _authMode = AUTH_NONE;
        [self status:@"配对失败：发送配对请求失败"];
        [self refresh];
        if (d) _Block_release(d);
        return;
    }
    [self status:@"配对请求已发送，请在车辆按键上确认…"];
}

// ---------- Display cap ----------
- (void)displayCapTapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    _busy = YES; [self refresh];
    [self status:@"正在读取修复状态…"];
    [self request:displayCapReadRequest()
        matcher:^BOOL(NSData *fr) { return displayCapIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:NO
        done:^(NSData *frame, NSString *error) {
            _busy = NO; [self refresh];
            if (error) {
                [self status:@"未收到仪表显示修复回执，请使用配套灯效固件"];
                return;
            }
            BOOL actual = ((const uint8_t *)[frame bytes])[8] == 1;
            [self status:actual ? @"修复已开启 · 无显示上限" : @"修复已关闭 · 最高 25 km/h"];
            NSMutableArray *acts = [NSMutableArray array];
            [acts addObject:[self act:actual ? @"关闭 · 最高25 km/h" : @"关闭 · 最高25 km/h（当前）"
                style:0 block:^{ [self setDisplayCap:NO]; }]];
            [acts addObject:[self act:actual ? @"开启 · 无显示上限（当前）" : @"开启 · 无显示上限"
                style:0 block:^{ [self setDisplayCap:YES]; }]];
            [acts addObject:[self act:@"取消" style:1 block:nil]];
            [self alert:@"修复仪表25显示漏洞" message:@"开启取消25显示上限，重启后关闭" actions:acts];
        }];
}
- (void)setDisplayCap:(BOOL)target {
    if (!_authenticated || _busy) return;
    _busy = YES; [self refresh];
    [self status:@"正在设置…"];
    [self request:displayCapSetRequest(target)
        matcher:^BOOL(NSData *fr) { return displayCapIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:NO
        done:^(NSData *frame, NSString *error) {
            if (error || ((const uint8_t *)[frame bytes])[8] != (target ? 1 : 0)) {
                _busy = NO; [self refresh];
                [self status:@"未确认写入结果，点击重新读取"];
                return;
            }
            // independent readback
            [self request:displayCapReadRequest()
                matcher:^BOOL(NSData *fr) { return displayCapIsReply([fr bytes], [fr length]); }
                timeout:2.0 disconnectOnTimeout:NO
                done:^(NSData *frame2, NSString *error2) {
                    _busy = NO; [self refresh];
                    if (error2 || ((const uint8_t *)[frame2 bytes])[8] != (target ? 1 : 0)) {
                        [self status:@"未确认写入结果，点击重新读取"];
                        return;
                    }
                    [self status:target ? @"修复已开启 · 无显示上限（已回读确认）"
                                        : @"修复已关闭 · 最高 25 km/h（已回读确认）"];
                }];
        }];
}

// ---------- Lighting ----------
- (void)pLightTapped:(id)sender { [self openLighting:0]; }
- (void)rLightTapped:(id)sender { [self openLighting:1]; }
- (void)openLighting:(int)zone {
    if (!_authenticated || _busy || _otaBusy) return;
    _busy = YES; [self refresh];
    [self status:@"正在读取灯效配置…"];
    [self request:lightingReadRequest()
        matcher:^BOOL(NSData *fr) { return lightingIsReply([fr bytes], [fr length]); }
        timeout:5.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _busy = NO; [self refresh];
            if (error) {
                [self status:@"读取灯效失败，请确认已写入配套灯效固件"];
                return;
            }
            lightingParse([frame bytes], &_park, &_run);
            _hasLighting = YES;
            [self status:@"灯效配置已读取"];
            _editZone = zone;
            _edit = zone == 0 ? _park : _run;
            _colorTarget = 0;
            [self syncLightEditor];
            [_lightOverlay setHidden:NO];
        }];
}
- (UIView *)overlayPage:(NSString *)title backAction:(SEL)back {
    UIView *root = [self view];
    CGRect bounds = [root bounds];
    UIView *page = [[[UIView alloc] initWithFrame:bounds] autorelease];
    [page setBackgroundColor:[UIColor whiteColor]];
    [page setAutoresizingMask:2 | 16];
    UIScrollView *scroll = [[[UIScrollView alloc] initWithFrame:bounds] autorelease];
    [scroll setAutoresizingMask:2 | 16];
    [scroll setShowsVerticalScrollIndicator:NO];
    [page addSubview:scroll];
    UIView *content = [[[UIView alloc] initWithFrame:CGRectMake(0,0,bounds.size.width,1400)] autorelease];
    [content setAutoresizingMask:2];
    [scroll addSubview:content];
    [scroll setContentSize:CGSizeMake(bounds.size.width, 1400)];
    UIButton *backB = [self pillButton:@"‹ 返回" primary:NO action:back];
    [backB setFrame:CGRectMake(22, 56, 96, 44)];
    [content addSubview:backB];
    UILabel *t = [self label:title size:24 color:cText() bold:YES];
    [t setFrame:CGRectMake(132, 60, bounds.size.width - 154, 36)];
    [content addSubview:t];
    [page setHidden:YES];
    [root addSubview:page];
    // stash content view in tag-accessible way via first subview chain
    return page;
}
- (UIView *)overlayContent:(UIView *)page {
    UIScrollView *scroll = [[page subviews] objectAtIndex:0];
    return [[scroll subviews] objectAtIndex:0];
}
- (NSArray *)modeNames {
    NSMutableArray *a = [NSMutableArray array];
    [a addObject:@"常亮"]; [a addObject:@"爆闪"]; [a addObject:@"呼吸"];
    [a addObject:@"交替"]; [a addObject:@"彩虹"];
    return a;
}
- (void)buildModeRow:(UIView *)content y:(CGFloat)y buttons:(NSMutableArray *)buttons action:(SEL)action {
    CGFloat cw = _contentW;
    CGFloat bw = (cw - 32) / 5;
    NSArray *names = [self modeNames];
    for (int i = 0; i < 5; i++) {
        UIButton *b = [UIButton buttonWithType:0];
        [b setFrame:CGRectMake(22 + i * (bw + 8), y, bw, 48)];
        [b setTitle:[names objectAtIndex:i] forState:0];
        [[b titleLabel] setFont:fontMed(15)];
        [[b layer] setCornerRadius:16];
        [[b layer] setMasksToBounds:YES];
        [b setTag:i];
        [b addTarget:self action:action forControlEvents:64];
        [b setAutoresizingMask:2];
        [content addSubview:b];
        [buttons addObject:b];
    }
}
- (void)styleModeButtons:(NSMutableArray *)buttons selected:(int)sel {
    for (NSUInteger i = 0; i < [buttons count]; i++) {
        UIButton *b = [buttons objectAtIndex:i];
        BOOL on = (int)i == sel;
        [b setBackgroundColor:on ? cAccent() : cSurface()];
        [b setTitleColor:on ? [UIColor whiteColor] : cMuted() forState:0];
    }
}
- (void)buildColorControls:(UIView *)content y:(CGFloat)y
    preview:(UIView **)preview hex:(UILabel **)hex
    r:(UISlider **)rs g:(UISlider **)gs b:(UISlider **)bs
    presetAction:(SEL)presetAction sliderAction:(SEL)sliderAction {
    CGFloat cw = _contentW;
    *preview = [[[UIView alloc] initWithFrame:CGRectMake(22, y, 64, 64)] autorelease];
    [[*preview layer] setCornerRadius:20];
    [[*preview layer] setMasksToBounds:YES];
    [content addSubview:*preview];
    *hex = [self label:@"#FF69B4" size:20 color:cText() bold:YES];
    [*hex setFrame:CGRectMake(102, y + 18, cw - 124, 28)];
    [content addSubview:*hex];
    y += 80;
    static const int presets[8][3] = {
        {255,105,180},{255,48,61},{255,215,64},{57,233,152},
        {39,184,255},{156,102,255},{255,255,255},{0,0,0}};
    CGFloat bw = (cw - 24) / 4;
    for (int i = 0; i < 8; i++) {
        UIButton *b = [UIButton buttonWithType:0];
        [b setFrame:CGRectMake(22 + (i % 4) * (bw + 8), y + (i / 4) * 60, bw, 52)];
        [b setBackgroundColor:rgb(presets[i][0], presets[i][1], presets[i][2])];
        [[b layer] setCornerRadius:16];
        [[b layer] setMasksToBounds:YES];
        [[b layer] setBorderWidth:1];
        [[b layer] setBorderColor:[rgb(227,230,235) CGColor]];
        [b setTag:i];
        [b addTarget:self action:presetAction forControlEvents:64];
        [b setAutoresizingMask:2];
        [content addSubview:b];
    }
    y += 128;
    const char *names[3] = {"R", "G", "B"};
    UISlider **sliders[3] = {rs, gs, bs};
    for (int i = 0; i < 3; i++) {
        UILabel *l = [self label:[NSString stringWithUTF8String:names[i]] size:15 color:cMuted() bold:YES];
        [l setFrame:CGRectMake(22, y + i * 44, 24, 24)];
        [content addSubview:l];
        UISlider *s = [[[UISlider alloc] initWithFrame:CGRectMake(54, y + i * 44 - 4, cw - 32, 32)] autorelease];
        [s setMinimumValue:0];
        [s setMaximumValue:255];
        [s setMinimumTrackTintColor:cAccent()];
        [s setTag:i];
        [s addTarget:self action:sliderAction forControlEvents:4096];
        [s setAutoresizingMask:2];
        [content addSubview:s];
        *sliders[i] = s;
    }
}
- (void)syncColorControls:(UIView *)preview hex:(UILabel *)hex
    r:(UISlider *)rs g:(UISlider *)gs b:(UISlider *)bs red:(int)r green:(int)g blue:(int)b {
    [preview setBackgroundColor:rgb(r, g, b)];
    [hex setText:[NSString stringWithFormat:@"#%02X%02X%02X", r, g, b]];
    [rs setValue:r animated:NO];
    [gs setValue:g animated:NO];
    [bs setValue:b animated:NO];
}
static const int kPresets[8][3] = {
    {255,105,180},{255,48,61},{255,215,64},{57,233,152},
    {39,184,255},{156,102,255},{255,255,255},{0,0,0}};

- (void)buildLightOverlay {
    _lightOverlay = [[self overlayPage:@"灯效" backAction:@selector(lightBack:)] retain];
    UIView *content = [self overlayContent:_lightOverlay];
    CGFloat cw = _contentW;
    _lightTitle = [[self label:@"P 档灯" size:15 color:cMuted() bold:YES] retain];
    [_lightTitle setFrame:CGRectMake(22, 116, cw, 22)];
    [content addSubview:_lightTitle];
    UILabel *mLabel = [self label:@"灯效" size:15 color:cMuted() bold:YES];
    [mLabel setFrame:CGRectMake(22, 146, cw, 22)];
    [content addSubview:mLabel];
    [self buildModeRow:content y:174 buttons:_modeButtons action:@selector(lightModeTapped:)];
    _hzLabel = [[self label:@"爆闪频率 4 Hz" size:15 color:cText() bold:NO] retain];
    [_hzLabel setFrame:CGRectMake(22, 238, cw, 22)];
    [content addSubview:_hzLabel];
    _hzSlider = [[[UISlider alloc] initWithFrame:CGRectMake(22, 264, cw, 32)] autorelease];
    [_hzSlider setMinimumValue:1];
    [_hzSlider setMaximumValue:10];
    [_hzSlider setMinimumTrackTintColor:cAccent()];
    [_hzSlider addTarget:self action:@selector(lightHzChanged:) forControlEvents:4096];
    [_hzSlider setAutoresizingMask:2];
    [content addSubview:_hzSlider];
    _color1Tab = [[self pillButton:@"颜色1" primary:YES action:@selector(colorTab1:)] retain];
    [_color1Tab setFrame:CGRectMake(22, 312, (cw - 12) / 2, 48)];
    [content addSubview:_color1Tab];
    _color2Tab = [[self pillButton:@"颜色2" primary:NO action:@selector(colorTab2:)] retain];
    [_color2Tab setFrame:CGRectMake(34 + (cw - 12) / 2, 312, (cw - 12) / 2, 48)];
    [content addSubview:_color2Tab];
    UIView *preview = nil; UILabel *hex = nil;
    UISlider *rs = nil, *gs = nil, *bs = nil;
    [self buildColorControls:content y:376 preview:&preview hex:&hex r:&rs g:&gs b:&bs
        presetAction:@selector(lightPreset:) sliderAction:@selector(lightRgbChanged:)];
    _colorPreview = [preview retain];
    _colorHexLabel = [hex retain];
    _rSlider = [rs retain]; _gSlider = [gs retain]; _bSlider = [bs retain];
    _powerEntryBtn = [[self opButton:@"功率触发灯效\n超过功率阈值时切换行车灯动画" key:nil
        action:@selector(powerEntryTapped:)] retain];
    [_powerEntryBtn setFrame:CGRectMake(44, 800, cw - 44, 70)];
    [content addSubview:_powerEntryBtn];
    _lightStatus = [[self label:@"设置仅本次开机有效" size:14 color:cMuted() bold:NO] retain];
    [_lightStatus setFrame:CGRectMake(22, 886, cw, 22)];
    [_lightStatus setTextAlignment:1];
    [content addSubview:_lightStatus];
    UIButton *apply = [self pillButton:@"应用设置" primary:YES action:@selector(lightApply:)];
    [apply setFrame:CGRectMake(22, 916, cw, 56)];
    [content addSubview:apply];
    UIButton *reset = [self pillButton:@"恢复默认" primary:NO action:@selector(lightReset:)];
    [reset setFrame:CGRectMake(22, 984, cw, 52)];
    [content addSubview:reset];
}
- (void)lightBack:(id)sender { [_lightOverlay setHidden:YES]; }
- (void)syncLightEditor {
    [_lightTitle setText:_editZone == 0 ? @"P 档灯" : @"行车灯"];
    [self styleModeButtons:_modeButtons selected:_edit.mode];
    [_hzLabel setText:[NSString stringWithFormat:@"爆闪频率 %d Hz", _edit.hz]];
    [_hzSlider setValue:_edit.hz animated:NO];
    BOOL showHz = _edit.mode == 1;
    [_hzLabel setHidden:!showHz];
    [_hzSlider setHidden:!showHz];
    BOOL showColor2 = _edit.mode == 3;
    [_color2Tab setHidden:!showColor2];
    BOOL rainbow = _edit.mode == 4;
    [_color1Tab setHidden:rainbow];
    if (rainbow) _colorTarget = 0;
    if (!showColor2) _colorTarget = 0;
    [_color1Tab setBackgroundColor:_colorTarget == 0 ? cAccent() : rgb(238,240,243)];
    [_color1Tab setTitleColor:_colorTarget == 0 ? [UIColor whiteColor] : cText() forState:0];
    [_color2Tab setBackgroundColor:_colorTarget == 1 ? cAccent() : rgb(238,240,243)];
    [_color2Tab setTitleColor:_colorTarget == 1 ? [UIColor whiteColor] : cText() forState:0];
    int r = _colorTarget ? _edit.r2 : _edit.r;
    int g = _colorTarget ? _edit.g2 : _edit.g;
    int b = _colorTarget ? _edit.b2 : _edit.b;
    [self syncColorControls:_colorPreview hex:_colorHexLabel r:_rSlider g:_gSlider b:_bSlider
        red:r green:g blue:b];
    [_powerEntryBtn setHidden:_editZone != 1];
    [_lightStatus setText:_edit.mode == 4 ? @"自动循环变色，设置仅本次开机有效"
        : (_editZone == 1 ? @"常亮沿用原厂功率变色，动画保持所选颜色，设置仅本次开机有效"
                          : @"黑色关闭本组灯光，设置仅本次开机有效")];
}
- (void)lightModeTapped:(UIButton *)sender {
    _edit.mode = (int)[sender tag];
    if (_edit.mode == 3 && _edit.r == _edit.r2 && _edit.g == _edit.g2 && _edit.b == _edit.b2) {
        if (_editZone == 0) { _edit.r2 = 0; _edit.g2 = 215; _edit.b2 = 255; }
        else { _edit.r2 = 255; _edit.g2 = 79; _edit.b2 = 216; }
        if (_edit.r == _edit.r2 && _edit.g == _edit.g2 && _edit.b == _edit.b2) {
            _edit.r2 = 255 - _edit.r; _edit.g2 = 255 - _edit.g; _edit.b2 = 255 - _edit.b;
        }
    }
    [self syncLightEditor];
}
- (void)lightHzChanged:(UISlider *)sender {
    _edit.hz = (int)([sender value] + 0.5f);
    if (_edit.hz < 1) _edit.hz = 1;
    if (_edit.hz > 10) _edit.hz = 10;
    [_hzLabel setText:[NSString stringWithFormat:@"爆闪频率 %d Hz", _edit.hz]];
}
- (void)colorTab1:(id)sender { _colorTarget = 0; [self syncLightEditor]; }
- (void)colorTab2:(id)sender { _colorTarget = 1; [self syncLightEditor]; }
- (void)setEditColor:(int)r g:(int)g b:(int)b {
    if (_colorTarget) { _edit.r2 = r; _edit.g2 = g; _edit.b2 = b; }
    else { _edit.r = r; _edit.g = g; _edit.b = b; }
    [self syncLightEditor];
}
- (void)lightPreset:(UIButton *)sender {
    int i = (int)[sender tag];
    [self setEditColor:kPresets[i][0] g:kPresets[i][1] b:kPresets[i][2]];
}
- (void)lightRgbChanged:(UISlider *)sender {
    int v = (int)([sender value] + 0.5f);
    int r = _colorTarget ? _edit.r2 : _edit.r;
    int g = _colorTarget ? _edit.g2 : _edit.g;
    int b = _colorTarget ? _edit.b2 : _edit.b;
    if ([sender tag] == 0) r = v; else if ([sender tag] == 1) g = v; else b = v;
    [self setEditColor:r g:g b:b];
}
- (void)lightApply:(id)sender { [self applyLighting:_edit]; }
- (void)lightReset:(id)sender {
    _edit = lightDefault(_editZone);
    [self syncLightEditor];
    [self applyLighting:_edit];
}
- (void)applyLighting:(LightState)state {
    if (_busy) return;
    LightState park = _editZone == 0 ? state : _park;
    LightState run = _editZone == 1 ? state : _run;
    _busy = YES; [self refresh];
    [_lightStatus setText:@"等待车辆回执"];
    [self request:lightingSetRequest(park, run)
        matcher:^BOOL(NSData *fr) { return lightingIsReply([fr bytes], [fr length]); }
        timeout:5.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _busy = NO; [self refresh];
            if (error) {
                [_lightStatus setText:@"未确认：车辆响应超时"];
                return;
            }
            LightState p, r;
            lightingParse([frame bytes], &p, &r);
            _park = p; _run = r;
            _edit = _editZone == 0 ? p : r;
            [self syncLightEditor];
            [_lightStatus setText:@"已应用"];
            [self status:@"灯效已应用"];
        }];
}
- (void)powerEntryTapped:(id)sender {
    [_lightOverlay setHidden:YES];
    [self openPeak];
}

// ---------- Power diagnostic ----------
- (void)buildDiagOverlay {
    _diagOverlay = [[self overlayPage:@"功率诊断" backAction:@selector(diagBack:)] retain];
    UIView *content = [self overlayContent:_diagOverlay];
    CGFloat cw = _contentW;
    UIView *card = [self card:CGRectMake(22, 124, cw, 190) color:cSurface() radius:28];
    [content addSubview:card];
    UILabel *small = [self label:@"当前 raw" size:15 color:cMuted() bold:YES];
    [small setFrame:CGRectMake(22, 20, cw - 44, 22)];
    [card addSubview:small];
    _diagRaw = [[self label:@"—" size:52 color:cAccent() bold:YES] retain];
    [_diagRaw setFrame:CGRectMake(22, 48, cw - 44, 66)];
    [card addSubview:_diagRaw];
    _diagStatus = [[self label:@"尚未开始" size:15 color:cMuted() bold:NO] retain];
    [_diagStatus setFrame:CGRectMake(22, 126, cw - 44, 22)];
    [card addSubview:_diagStatus];
    UILabel *note = [self label:@"原始数值，未标定为瓦数" size:14 color:cMuted() bold:NO];
    [note setFrame:CGRectMake(22, 152, cw - 44, 20)];
    [card addSubview:note];
    _diagDetail = [[self label:@"归一化：—\n除数：—\ntick：—" size:16 color:cText() bold:NO] retain];
    [_diagDetail setFrame:CGRectMake(44, 338, cw - 44, 90)];
    [content addSubview:_diagDetail];
    _diagToggleBtn = [[self pillButton:@"开始读取" primary:YES action:@selector(diagToggle:)] retain];
    [_diagToggleBtn setFrame:CGRectMake(22, 448, cw, 56)];
    [content addSubview:_diagToggleBtn];
}
- (void)diagTapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    [_diagOverlay setHidden:NO];
}
- (void)diagBack:(id)sender {
    _diagRunning = NO;
    [_diagToggleBtn setTitle:@"开始读取" forState:0];
    [_diagOverlay setHidden:YES];
}
- (void)diagToggle:(id)sender {
    if (_diagRunning) {
        _diagRunning = NO;
        [_diagRaw setText:@"—"];
        [_diagStatus setText:@"已暂停"];
        [_diagToggleBtn setTitle:@"继续读取" forState:0];
        return;
    }
    _diagRunning = YES;
    _diagFailures = 0;
    [_diagStatus setText:@"正在读取…"];
    [_diagToggleBtn setTitle:@"暂停读取" forState:0];
    [self diagPoll];
}
- (void)diagPoll {
    if (!_diagRunning || _diagInFlight) return;
    if (!_authenticated) {
        _diagRunning = NO;
        [_diagStatus setText:@"已停止：车辆已断开"];
        [_diagToggleBtn setTitle:@"已断开" forState:0];
        return;
    }
    _diagInFlight = YES;
    [self request:powerDiagRequest()
        matcher:^BOOL(NSData *fr) { return powerDiagIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _diagInFlight = NO;
            if (!_diagRunning) return;
            double delay = 0.5;
            if (error) {
                _diagFailures++;
                [_diagRaw setText:@"—"];
                [_diagStatus setText:@"读取失败：车辆响应超时"];
                delay = _diagFailures * 1.0;
                if (delay > 3.0) delay = 3.0;
            } else {
                _diagFailures = 0;
                const uint8_t *f = [frame bytes];
                int flags = f[8];
                int normalized = le16s(f+9), raw = le16s(f+11), divisor = le16s(f+13);
                uint32_t tick = (uint32_t)le32(f+15);
                if (flags & 2) {
                    [_diagRaw setText:[NSString stringWithFormat:@"%d", raw]];
                    [_diagStatus setText:@"已更新"];
                } else {
                    [_diagRaw setText:@"—"];
                    [_diagStatus setText:@"功率 raw 不可用"];
                }
                [_diagDetail setText:[NSString stringWithFormat:
                    @"归一化：%@\n除数：%@\ntick：%u",
                    (flags & 1) ? [NSString stringWithFormat:@"%d", normalized] : @"无效",
                    (flags & 4) ? [NSString stringWithFormat:@"%d", divisor] : @"无效",
                    tick]];
            }
            [self performSelector:@selector(diagPoll) withObject:nil afterDelay:delay];
        }];
}

// ---------- Power peak ----------
- (void)buildPeakOverlay {
    _peakOverlay = [[self overlayPage:@"功率动画" backAction:@selector(peakBack:)] retain];
    UIView *content = [self overlayContent:_peakOverlay];
    CGFloat cw = _contentW;
    UIView *card = [self card:CGRectMake(22, 124, cw, 170) color:cSurface() radius:28];
    [content addSubview:card];
    UILabel *small = [self label:@"当前 / 本次峰值" size:15 color:cMuted() bold:YES];
    [small setFrame:CGRectMake(22, 18, cw - 44, 22)];
    [card addSubview:small];
    _peakPercent = [[self label:@"—" size:44 color:cAccent() bold:YES] retain];
    [_peakPercent setFrame:CGRectMake(22, 44, cw - 44, 56)];
    [card addSubview:_peakPercent];
    _peakState = [[self label:@"等待取样" size:15 color:cMuted() bold:NO] retain];
    [_peakState setFrame:CGRectMake(22, 108, cw - 44, 22)];
    [card addSubview:_peakState];
    _peakReadings = [[self label:@"raw —  ·  峰值 —" size:15 color:cMuted() bold:NO] retain];
    [_peakReadings setFrame:CGRectMake(22, 134, cw - 44, 22)];
    [card addSubview:_peakReadings];
    UILabel *enLabel = [self label:@"启用功率灯效" size:16 color:cText() bold:YES];
    [enLabel setFrame:CGRectMake(22, 314, 200, 28)];
    [content addSubview:enLabel];
    _peakEnableBtn = [[self pillButton:@"已停用" primary:NO action:@selector(peakEnableToggle:)] retain];
    [_peakEnableBtn setFrame:CGRectMake(22 + cw - 130, 308, 130, 44)];
    [content addSubview:_peakEnableBtn];
    _peakThreshLabel = [[self label:@"触发阈值 50%" size:16 color:cText() bold:YES] retain];
    [_peakThreshLabel setFrame:CGRectMake(22, 368, cw, 24)];
    [content addSubview:_peakThreshLabel];
    _peakThreshSlider = [[[UISlider alloc] initWithFrame:CGRectMake(22, 396, cw, 32)] autorelease];
    [_peakThreshSlider setMinimumValue:0];
    [_peakThreshSlider setMaximumValue:100];
    [_peakThreshSlider setMinimumTrackTintColor:cAccent()];
    [_peakThreshSlider addTarget:self action:@selector(peakThreshChanged:) forControlEvents:4096];
    [_peakThreshSlider setAutoresizingMask:2];
    [content addSubview:_peakThreshSlider];
    UILabel *thHint = [self label:@"超过阈值时使用以下灯效，回落后恢复行车灯设置" size:14 color:cMuted() bold:NO];
    [thHint setFrame:CGRectMake(22, 432, cw, 22)];
    [content addSubview:thHint];
    [self buildModeRow:content y:466 buttons:_peakModeButtons action:@selector(peakModeTapped:)];
    _peakHzLabel = [[self label:@"爆闪频率 4 Hz" size:15 color:cText() bold:NO] retain];
    [_peakHzLabel setFrame:CGRectMake(22, 530, cw, 22)];
    [content addSubview:_peakHzLabel];
    _peakHzSlider = [[[UISlider alloc] initWithFrame:CGRectMake(22, 556, cw, 32)] autorelease];
    [_peakHzSlider setMinimumValue:1];
    [_peakHzSlider setMaximumValue:10];
    [_peakHzSlider setMinimumTrackTintColor:cAccent()];
    [_peakHzSlider addTarget:self action:@selector(peakHzChanged:) forControlEvents:4096];
    [_peakHzSlider setAutoresizingMask:2];
    [content addSubview:_peakHzSlider];
    _peakColor1Tab = [[self pillButton:@"颜色1" primary:YES action:@selector(peakTab1:)] retain];
    [_peakColor1Tab setFrame:CGRectMake(22, 604, (cw - 12) / 2, 48)];
    [content addSubview:_peakColor1Tab];
    _peakColor2Tab = [[self pillButton:@"颜色2" primary:NO action:@selector(peakTab2:)] retain];
    [_peakColor2Tab setFrame:CGRectMake(34 + (cw - 12) / 2, 604, (cw - 12) / 2, 48)];
    [content addSubview:_peakColor2Tab];
    UIView *preview = nil; UILabel *hex = nil;
    UISlider *rs = nil, *gs = nil, *bs = nil;
    [self buildColorControls:content y:668 preview:&preview hex:&hex r:&rs g:&gs b:&bs
        presetAction:@selector(peakPreset:) sliderAction:@selector(peakRgbChanged:)];
    _peakPreview = [preview retain];
    _peakColorHex = [hex retain];
    _peakR = [rs retain]; _peakG = [gs retain]; _peakB = [bs retain];
    UIButton *relearn = [self pillButton:@"重新学习峰值" primary:NO action:@selector(peakClear:)];
    [relearn setFrame:CGRectMake(22, 1092, cw, 52)];
    [content addSubview:relearn];
    _peakMsg = [[self label:@"相对 raw 峰值，非额定功率百分比" size:14 color:cMuted() bold:NO] retain];
    [_peakMsg setFrame:CGRectMake(22, 1158, cw, 22)];
    [_peakMsg setTextAlignment:1];
    [content addSubview:_peakMsg];
    UIButton *apply = [self pillButton:@"应用设置" primary:YES action:@selector(peakApply:)];
    [apply setFrame:CGRectMake(22, 1188, cw, 56)];
    [content addSubview:apply];
}
- (void)openPeak {
    if (!_authenticated || _busy || _otaBusy) return;
    _busy = YES; [self refresh];
    [self status:@"正在读取功率峰值…"];
    [self request:peakReadRequest()
        matcher:^BOOL(NSData *fr) { return peakIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _busy = NO; [self refresh];
            if (error) {
                [self status:@"未读取到功率峰值回执，请确认已写入配套 v13 固件"];
                return;
            }
            peakParse([frame bytes], &_peak);
            _peakColorTarget = 0;
            [self syncPeakEditor];
            [_peakOverlay setHidden:NO];
            _peakRunning = YES;
            _peakFailures = 0;
            [self performSelector:@selector(peakPoll) withObject:nil afterDelay:0.5];
        }];
}
- (void)peakBack:(id)sender {
    _peakRunning = NO;
    [_peakOverlay setHidden:YES];
}
- (void)syncPeakEditor {
    BOOL percentValid = (_peak.flags & 1) && (_peak.flags & 2) && _peak.raw >= 0;
    [_peakPercent setText:percentValid
        ? [NSString stringWithFormat:@"%d%%", _peak.percent] : @"—"];
    NSString *state;
    if (!(_peak.flags & 8)) state = @"等待取样";
    else if (_peak.flags & 4) state = @"已触发";
    else if ((_peak.flags & 1) && _peak.raw < 0) state = @"负 raw";
    else if (!(_peak.flags & 1)) state = @"暂无有效数值";
    else state = @"未触发";
    [_peakState setText:state];
    [_peakReadings setText:[NSString stringWithFormat:@"raw %@  ·  峰值 %@",
        (_peak.flags & 1) ? [NSString stringWithFormat:@"%d", _peak.raw] : @"不可用",
        (_peak.flags & 2) ? [NSString stringWithFormat:@"%d", _peak.peak] : @"尚未学到正值"]];
    [_peakEnableBtn setTitle:_peak.enabled ? @"已启用" : @"已停用" forState:0];
    [_peakEnableBtn setBackgroundColor:_peak.enabled ? cAccent() : rgb(238,240,243)];
    [_peakEnableBtn setTitleColor:_peak.enabled ? [UIColor whiteColor] : cText() forState:0];
    [_peakThreshLabel setText:[NSString stringWithFormat:@"触发阈值 %d%%", _peak.threshold]];
    [_peakThreshSlider setValue:_peak.threshold animated:NO];
    [self styleModeButtons:_peakModeButtons selected:_peak.mode];
    [_peakHzLabel setText:[NSString stringWithFormat:@"爆闪频率 %d Hz", _peak.hz]];
    [_peakHzSlider setValue:_peak.hz animated:NO];
    BOOL showHz = _peak.mode == 1;
    [_peakHzLabel setHidden:!showHz];
    [_peakHzSlider setHidden:!showHz];
    [_peakColor2Tab setHidden:_peak.mode != 3];
    [_peakColor1Tab setHidden:_peak.mode == 4];
    if (_peak.mode != 3) _peakColorTarget = 0;
    [_peakColor1Tab setBackgroundColor:_peakColorTarget == 0 ? cAccent() : rgb(238,240,243)];
    [_peakColor1Tab setTitleColor:_peakColorTarget == 0 ? [UIColor whiteColor] : cText() forState:0];
    [_peakColor2Tab setBackgroundColor:_peakColorTarget == 1 ? cAccent() : rgb(238,240,243)];
    [_peakColor2Tab setTitleColor:_peakColorTarget == 1 ? [UIColor whiteColor] : cText() forState:0];
    int r = _peakColorTarget ? _peak.r2 : _peak.r;
    int g = _peakColorTarget ? _peak.g2 : _peak.g;
    int b = _peakColorTarget ? _peak.b2 : _peak.b;
    [self syncColorControls:_peakPreview hex:_peakColorHex r:_peakR g:_peakG b:_peakB
        red:r green:g blue:b];
}
- (void)peakPoll {
    if (!_peakRunning || _peakInFlight || _busy) {
        if (_peakRunning)
            [self performSelector:@selector(peakPoll) withObject:nil afterDelay:0.5];
        return;
    }
    if (!_authenticated) {
        _peakRunning = NO;
        [_peakPercent setText:@"—"];
        [_peakState setText:@"已断开"];
        return;
    }
    _peakInFlight = YES;
    [self request:peakReadRequest()
        matcher:^BOOL(NSData *fr) { return peakIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _peakInFlight = NO;
            if (!_peakRunning) return;
            double delay = 0.5;
            if (error) {
                _peakFailures++;
                [_peakPercent setText:@"—"];
                [_peakState setText:@"读取失败"];
                delay = _peakFailures * 1.0;
                if (delay > 3.0) delay = 3.0;
            } else {
                _peakFailures = 0;
                PeakSnap snap;
                peakParse([frame bytes], &snap);
                // keep local edits, update live fields only
                _peak.flags = snap.flags; _peak.raw = snap.raw;
                _peak.peak = snap.peak; _peak.percent = snap.percent;
                _peak.tick = snap.tick;
                [self syncPeakEditor];
            }
            [self performSelector:@selector(peakPoll) withObject:nil afterDelay:delay];
        }];
}
- (void)peakEnableToggle:(id)sender {
    _peak.enabled = !_peak.enabled;
    [self syncPeakEditor];
}
- (void)peakThreshChanged:(UISlider *)sender {
    _peak.threshold = (int)([sender value] + 0.5f);
    [_peakThreshLabel setText:[NSString stringWithFormat:@"触发阈值 %d%%", _peak.threshold]];
}
- (void)peakModeTapped:(UIButton *)sender {
    _peak.mode = (int)[sender tag];
    if (_peak.mode == 3 && _peak.r == _peak.r2 && _peak.g == _peak.g2 && _peak.b == _peak.b2) {
        _peak.r2 = 0; _peak.g2 = 215; _peak.b2 = 255;
        if (_peak.r == _peak.r2 && _peak.g == _peak.g2 && _peak.b == _peak.b2) {
            _peak.r2 = 255 - _peak.r; _peak.g2 = 255 - _peak.g; _peak.b2 = 255 - _peak.b;
        }
    }
    [self syncPeakEditor];
}
- (void)peakHzChanged:(UISlider *)sender {
    _peak.hz = (int)([sender value] + 0.5f);
    if (_peak.hz < 1) _peak.hz = 1;
    if (_peak.hz > 10) _peak.hz = 10;
    [_peakHzLabel setText:[NSString stringWithFormat:@"爆闪频率 %d Hz", _peak.hz]];
}
- (void)peakTab1:(id)sender { _peakColorTarget = 0; [self syncPeakEditor]; }
- (void)peakTab2:(id)sender { _peakColorTarget = 1; [self syncPeakEditor]; }
- (void)setPeakColor:(int)r g:(int)g b:(int)b {
    if (_peakColorTarget) { _peak.r2 = r; _peak.g2 = g; _peak.b2 = b; }
    else { _peak.r = r; _peak.g = g; _peak.b = b; }
    [self syncPeakEditor];
}
- (void)peakPreset:(UIButton *)sender {
    int i = (int)[sender tag];
    [self setPeakColor:kPresets[i][0] g:kPresets[i][1] b:kPresets[i][2]];
}
- (void)peakRgbChanged:(UISlider *)sender {
    int v = (int)([sender value] + 0.5f);
    int r = _peakColorTarget ? _peak.r2 : _peak.r;
    int g = _peakColorTarget ? _peak.g2 : _peak.g;
    int b = _peakColorTarget ? _peak.b2 : _peak.b;
    if ([sender tag] == 0) r = v; else if ([sender tag] == 1) g = v; else b = v;
    [self setPeakColor:r g:g b:b];
}
- (void)peakApply:(id)sender {
    if (_busy || _peakInFlight) return;
    _busy = YES;
    [_peakMsg setText:@"正在应用…"];
    PeakSnap want = _peak;
    [self request:peakSetRequest(&_peak)
        matcher:^BOOL(NSData *fr) { return peakIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _busy = NO;
            if (error) {
                [_peakMsg setText:@"未确认：车辆响应超时"];
                return;
            }
            PeakSnap got;
            peakParse([frame bytes], &got);
            _peak = got;
            [self syncPeakEditor];
            BOOL ok = got.enabled == want.enabled && got.threshold == want.threshold
                && got.mode == want.mode && got.hz == want.hz
                && got.r == want.r && got.g == want.g && got.b == want.b
                && got.r2 == want.r2 && got.g2 == want.g2 && got.b2 == want.b2;
            [_peakMsg setText:ok ? @"已应用" : @"未确认：回执与设置不一致"];
            if (ok) [self status:@"功率触发灯效已应用"];
        }];
}
- (void)peakClear:(id)sender {
    if (_busy || _peakInFlight) return;
    _busy = YES;
    [_peakMsg setText:@"正在重新学习…"];
    [self request:peakClearRequest()
        matcher:^BOOL(NSData *fr) { return peakIsReply([fr bytes], [fr length]); }
        timeout:2.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            _busy = NO;
            if (error) {
                [_peakMsg setText:@"未确认：车辆响应超时"];
                return;
            }
            PeakSnap got;
            peakParse([frame bytes], &got);
            _peak.flags = got.flags; _peak.raw = got.raw;
            _peak.peak = got.peak; _peak.percent = got.percent; _peak.tick = got.tick;
            [self syncPeakEditor];
            [_peakMsg setText:@"已重新学习"];
        }];
}

// ---------- Firmware assets ----------
- (NSData *)assetData:(NSString *)name expectedSize:(NSUInteger)size sha256:(NSString *)sha {
    NSString *path = [[NSBundle mainBundle] pathForResource:name ofType:@"bin"];
    if (!path) path = [NSString stringWithFormat:@"%@/%@.bin",
        [[NSBundle mainBundle] bundlePath], name];
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) return nil;
    if (size && [data length] != size) return nil;
    if (sha) {
        uint8_t digest[32];
        sha256([data bytes], [data length], digest);
        if (![hexString(digest, 32) isEqualToString:sha]) return nil;
    }
    return data;
}
- (void)confirmFinal:(NSString *)target block:(VoidBlock)blk {
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"确认写入" style:2 block:blk]];
    [self alert:@"二次确认"
        message:[NSString stringWithFormat:@"即将向 %@ 写入固件\n\n再次确认继续写入", target]
        actions:acts];
}
- (void)startDisFirmware:(NSData *)data kind:(NSString *)kind {
    if (!data) { [self status:@"固件校验失败，未写入"]; return; }
    [self startBleOta:data board:0x01 kind:kind];
}
- (void)startTftFirmwareBle:(NSData *)data kind:(NSString *)kind {
    if (!data) { [self status:@"固件校验失败，未写入"]; return; }
    [self startBleOta:data board:0x23 kind:kind];
}
- (void)v13Tapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"写入 DIS" style:2 block:^{
        NSData *data = [self assetData:@"DIS_v601_v4_Lighting_BLE_v13_SingleColorFix_blueEncrypt"
            expectedSize:392968
            sha256:@"58ff2b11bd4efca6be15529f1f828cbf10e952f47a1343f65156444c5ab32dbb"];
        [self startDisFirmware:data kind:@"灯效固件 v13"];
    }]];
    [self alert:@"写入灯效固件 v13"
        message:@"MZMIX2024 / ACM32F403 / DIS v601\n\nP 档、行车灯与功率触发灯效，支持 1–10 Hz 爆闪\n请确认本车仪表型号一致"
        actions:acts];
}
- (void)disStockTapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"继续" style:0 block:^{
        [self confirmFinal:@"DIS 仪表控制器" block:^{
            NSData *data = [self assetData:@"DIS_WMDLB25FKA0960_v601_blueEncrypt"
                expectedSize:385024
                sha256:@"7b1fe3e991e46bd17ae0f5bfd817efcaa00b94a4c895b58752c1e3742321e6f5"];
            [self startDisFirmware:data kind:@"DIS 原厂固件"];
        }];
    }]];
    [self alert:@"确认恢复固件"
        message:@"目标：DIS 仪表控制器\n\n写入期间保持车辆上电，不要锁车或断开蓝牙"
        actions:acts];
}
- (void)disSpeedTapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"继续" style:0 block:^{
        [self confirmFinal:@"DIS 仪表控制器" block:^{
            NSData *data = [self assetData:@"DIS_WMDLB25FKA0960_v601_speed"
                expectedSize:385024
                sha256:@"896707acff852ba2c8902ad6c9b424690130e72b3b2f5094ea0f0b3939b99973"];
            [self startDisFirmware:data kind:@"DIS 速度解锁固件"];
        }];
    }]];
    [self alert:@"确认写入速度解锁固件"
        message:@"目标：DIS 仪表控制器\n\n此固件只解除仪表速度显示上限，不包含灯条或其他显示修改\n\n写入期间保持车辆上电，不要锁车或断开蓝牙"
        actions:acts];
}
- (void)tftChoiceAlert:(NSString *)title message:(NSString *)message
    wifiBlock:(VoidBlock)wifi bleBlock:(VoidBlock)ble {
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"蓝牙" style:0 block:^{
        [self confirmFinal:@"TFT 显示屏（蓝牙）" block:ble];
    }]];
    [acts addObject:[self act:@"WIFI" style:0 block:^{
        [self confirmFinal:@"TFT 显示屏（Wi-Fi 高速）" block:wifi];
    }]];
    [self alert:title message:message actions:acts];
}
- (void)tftStockTapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    [self tftChoiceAlert:@"确认恢复固件"
        message:@"目标：TFT 显示屏\n\n仪表支持 Wi-Fi 时可选 Wi-Fi 写入，不支持或 Wi-Fi 连接失败时可选蓝牙写入\n写入期间保持车辆上电，不要锁车"
        wifiBlock:^{
            NSData *data = [self assetData:@"TFT_Z019CYX25E8C8297_v341_blueEncrypt"
                expectedSize:1791280
                sha256:@"6610f143cc2c11b0ede7815db923e775f0751aea42653995b7eb063c02583bfa"];
            [self startWifiOta:data kind:@"TFT 原厂固件"];
        }
        bleBlock:^{
            NSData *data = [self assetData:@"TFT_Z019CYX25E8C8297_v341_blueEncrypt"
                expectedSize:1791280
                sha256:@"6610f143cc2c11b0ede7815db923e775f0751aea42653995b7eb063c02583bfa"];
            [self startTftFirmwareBle:data kind:@"TFT 原厂固件"];
        }];
}
- (void)v17Tapped:(id)sender {
    if (!_authenticated || _busy || _otaBusy) return;
    [self tftChoiceAlert:@"MZMIX2024 TFT 电压·电流·功率 v17"
        message:@"TFT v341 POWER 面板，显示电压、电流和功率\n\n仅写入 TFT，不修改 DIS，固件已通过模拟显示和通信测试，实车通信与电流精度尚未验证"
        wifiBlock:^{
            NSData *data = [self assetData:@"TFT_Z019CYX25E8C8297_v341_power_panel_v17_blueEncrypt"
                expectedSize:1796400
                sha256:@"5d0d1864988425474c3e712601915f7e7b07e0c43cdfce8267c58a31862a8310"];
            [self startWifiOta:data kind:@"电压·电流·功率 v17"];
        }
        bleBlock:^{
            NSData *data = [self assetData:@"TFT_Z019CYX25E8C8297_v341_power_panel_v17_blueEncrypt"
                expectedSize:1796400
                sha256:@"5d0d1864988425474c3e712601915f7e7b07e0c43cdfce8267c58a31862a8310"];
            [self startTftFirmwareBle:data kind:@"电压·电流·功率 v17"];
        }];
}

// ---------- Local files ----------
- (void)selectDisTapped:(id)sender { [self pickFile:0]; }
- (void)selectTftTapped:(id)sender { [self pickFile:1]; }
- (void)pickFile:(int)target {
    if (_busy || _otaBusy) return;
    _pickTarget = target;
    NSMutableArray *types = [NSMutableArray array];
    [types addObject:@"public.data"];
    UIDocumentPickerViewController *picker =
        [[[UIDocumentPickerViewController alloc] initWithDocumentTypes:types inMode:0] autorelease];
    [picker setDelegate:self];
    [picker setAllowsMultipleSelection:NO];
    [self presentViewController:picker animated:YES completion:nil];
}
- (void)documentPicker:(UIDocumentPickerViewController *)controller
    didPickDocumentsAtURLs:(NSArray *)urls {
    if ([urls count] == 0) return;
    NSURL *url = [urls objectAtIndex:0];
    BOOL scoped = [url startAccessingSecurityScopedResource];
    NSData *data = [NSData dataWithContentsOfURL:url];
    if (scoped) [url stopAccessingSecurityScopedResource];
    NSString *name = [url lastPathComponent];
    if (!data || [data length] == 0) {
        [self status:@"固件文件为空"];
        return;
    }
    if (_pickTarget == 0) {
        [_localDis release]; _localDis = [data retain];
        [_localDisName release]; _localDisName = [name retain];
    } else {
        [_localTft release]; _localTft = [data retain];
        [_localTftName release]; _localTftName = [name retain];
    }
    [_localInfo setText:[NSString stringWithFormat:@"DIS：%@\nTFT：%@",
        _localDisName ? _localDisName : @"未选择",
        _localTftName ? _localTftName : @"未选择"]];
    [self status:[NSString stringWithFormat:@"已选择 %@（%lu B）", name,
        (unsigned long)[data length]]];
    [self refresh];
}
- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller {
}
- (void)writeDisTapped:(id)sender {
    if (!_authenticated) { [self status:@"请先完成车辆认证"]; return; }
    if (!_localDis) { [self status:@"请先选择 DIS 固件文件"]; return; }
    NSMutableArray *acts = [NSMutableArray array];
    [acts addObject:[self act:@"取消" style:1 block:nil]];
    [acts addObject:[self act:@"继续" style:0 block:^{
        [self confirmFinal:@"DIS 仪表控制器" block:^{
            [self startDisFirmware:_localDis kind:@"DIS 固件"];
        }];
    }]];
    [self alert:@"确认写入固件"
        message:[NSString stringWithFormat:@"目标：DIS 仪表控制器\n文件：%@\n\n写入期间保持车辆上电，不要锁车或断开蓝牙",
            _localDisName]
        actions:acts];
}
- (void)writeTftTapped:(id)sender {
    if (!_authenticated) { [self status:@"请先完成车辆认证"]; return; }
    if (!_localTft) { [self status:@"请先选择 TFT 固件文件"]; return; }
    [self tftChoiceAlert:@"确认写入 TFT 固件"
        message:[NSString stringWithFormat:@"目标：TFT 显示屏\n文件：%@\n大小：%lu B\n\nWi-Fi 高速模式走车机热点，约 10～30 秒完成，无 Wi-Fi 车型可选蓝牙兼容模式\n写入期间保持车辆上电，不要锁车",
            _localTftName, (unsigned long)[_localTft length]]
        wifiBlock:^{ [self startWifiOta:_localTft kind:@"TFT 固件"]; }
        bleBlock:^{ [self startTftFirmwareBle:_localTft kind:@"TFT 固件"]; }];
}

// ---------- BLE OTA ----------
- (void)showProgress:(NSString *)kind size:(NSUInteger)size {
    [_progressGroup setHidden:NO];
    [_progressLabel setText:[NSString stringWithFormat:@"%@ · %lu B", kind, (unsigned long)size]];
    [_progressDetail setText:@"固件已校验，准备写入"];
    CGRect f = [_progressFill frame];
    f.size.width = 0;
    [_progressFill setFrame:f];
}
- (void)updateProgress:(int)percent index:(int)index count:(int)count channel:(NSString *)channel {
    [_progressLabel setText:[NSString stringWithFormat:@"%@  %d%%", _otaKind, percent]];
    double elapsed = [[NSDate date] timeIntervalSince1970] - _otaStartAt;
    NSString *eta = @"剩余时间计算中";
    if (index > 0 && elapsed > 0) {
        double remain = elapsed / index * (count - index);
        eta = [NSString stringWithFormat:@"预计剩余 %02d:%02d",
            (int)(remain / 60), (int)remain % 60];
    }
    [_progressDetail setText:[NSString stringWithFormat:@"%@ · %d / %d 块 · %@",
        channel, index, count, eta]];
    CGFloat trackW = _contentW - 44;
    CGRect f = [_progressFill frame];
    f.origin.x = 0; f.origin.y = 26;
    f.size.width = trackW * percent / 100.0;
    f.size.height = 6;
    [_progressFill setFrame:f];
}
- (Matcher)iapMatcher:(int)board minAck:(int)minAck {
    return (Matcher)_Block_copy(^BOOL(NSData *frame) {
        const uint8_t *f = [frame bytes];
        NSUInteger n = [frame length];
        if (n < 7 || f[3] != board || f[4] != 0x3E || f[5] < 7 || f[5] > 11) return NO;
        if (minAck < 0) return YES;
        if (f[6] != 0) return YES;
        if (n < 11) return YES;
        return le32(f + 7) >= minAck;
    });
}
- (void)otaFail:(NSString *)message {
    _otaBusy = NO;
    _busy = NO;
    [_progressGroup setHidden:YES];
    [self status:[NSString stringWithFormat:@"%@ 写入失败：%@", _otaKind, message]];
    [self refresh];
}
- (void)startBleOta:(NSData *)data board:(int)board kind:(NSString *)kind {
    if (!_authenticated) { [self status:@"请先完成车辆认证"]; return; }
    if (_otaBusy || _busy) { [self status:@"已有固件操作正在执行"]; return; }
    if (!data || [data length] == 0) { [self status:@"固件文件为空"]; return; }
    _otaBusy = YES;
    [_otaData release]; _otaData = [data retain];
    _otaBoard = board;
    [_otaKind release]; _otaKind = [kind retain];
    _otaRetry = 0;
    _otaStartAt = [[NSDate date] timeIntervalSince1970];
    [self refresh];
    [self showProgress:kind size:[data length]];
    // plan chunks
    [_otaOffsets release]; _otaOffsets = [[NSMutableArray alloc] init];
    [_otaLens release]; _otaLens = [[NSMutableArray alloc] init];
    NSUInteger size = [data length];
    if (board == 0x01) {
        NSUInteger maxWrite = _tx ? [_peripheral maximumWriteValueLengthForType:1] : 0;
        _otaFast = maxWrite >= 237;
        NSUInteger maxChunk = _otaFast ? 224 : 128;
        NSUInteger off = 0;
        while (off < size) {
            NSUInteger sectorLeft = 4096 - (off % 4096);
            NSUInteger len = maxChunk;
            if (len > sectorLeft) len = sectorLeft;
            if (len > size - off) len = size - off;
            [_otaOffsets addObject:[NSNumber numberWithInt:(int)off]];
            [_otaLens addObject:[NSNumber numberWithInt:(int)len]];
            off += len;
        }
        [self log:[NSString stringWithFormat:@"[DIS OTA] %@ %lu B %@模式",
            kind, (unsigned long)size, _otaFast ? @"快速224" : @"标准128"]];
    } else {
        NSUInteger off = 0;
        while (off < size) {
            NSUInteger len = size - off < 128 ? size - off : 128;
            [_otaOffsets addObject:[NSNumber numberWithInt:(int)off]];
            [_otaLens addObject:[NSNumber numberWithInt:(int)len]];
            off += len;
        }
        [self log:[NSString stringWithFormat:@"[TFT OTA] %@ %lu B", kind, (unsigned long)size]];
    }
    _otaCount = (int)[_otaOffsets count];
    _otaIndex = 0;
    _otaNewProtocol = NO;
    _otaRespCount = 0;
    [self status:[NSString stringWithFormat:@"%@：准备 IAP BEGIN…", kind]];
    // BEGIN
    NSMutableData *payload = [NSMutableData data];
    uint8_t sizeLe[4] = {(uint8_t)size, (uint8_t)(size >> 8),
        (uint8_t)(size >> 16), (uint8_t)(size >> 24)};
    [payload appendBytes:sizeLe length:4];
    if (board == 0x23) {
        uint8_t digest[16];
        md5([data bytes], size, digest);
        [payload appendBytes:digest length:16];
    }
    NSData *begin = boardFrame(board, 7, 0, [payload bytes], [payload length]);
    [self request:begin matcher:[self iapMatcher:board minAck:-1]
        timeout:board == 0x01 ? 3.0 : 5.0 disconnectOnTimeout:YES
        done:^(NSData *frame, NSString *error) {
            if (error) { [self otaFail:@"IAP BEGIN 超时"]; return; }
            const uint8_t *f = [frame bytes];
            if (f[6] != 0) {
                [self otaFail:[NSString stringWithFormat:@"IAP BEGIN 被拒绝 status=%d", f[6]]];
                return;
            }
            if (_otaBoard == 0x23) {
                NSUInteger dataLen = [frame length] > 7 ? [frame length] - 7 : 0;
                const uint8_t *d = f + 7;
                _otaNewProtocol = dataLen >= 3;
                _otaRespCount = _otaNewProtocol ? le16u(d + 1) : 0;
                if (_otaNewProtocol && dataLen >= 7 && !(d[6] & 0x80)) {
                    int resume = le32(d + 3);
                    _otaIndex = resume > 0 ? resume + 1 : 0;
                    if (_otaIndex < 0 || _otaIndex > _otaCount) {
                        [self otaFail:@"断点续传索引非法"];
                        return;
                    }
                    if (_otaIndex > 0)
                        [self log:[NSString stringWithFormat:@"[TFT OTA] 断点续传自第 %d 包", _otaIndex]];
                }
            }
            [self otaWriteStep];
        }];
}
- (void)otaWriteStep {
    if (!_otaBusy) return;
    if (_otaIndex >= _otaCount) { [self otaCrcStep]; return; }
    int idx = _otaIndex;
    NSUInteger off = [[_otaOffsets objectAtIndex:idx] intValue];
    NSUInteger len = [[_otaLens objectAtIndex:idx] intValue];
    const uint8_t *bytes = [_otaData bytes];
    BOOL needResponse;
    int indexField;
    int minAck = -1;
    if (_otaBoard == 0x01) {
        needResponse = YES;
        indexField = idx & 0xFF;
    } else {
        needResponse = !_otaNewProtocol || _otaRespCount == 0
            || (idx + 1) % _otaRespCount == 0 || idx == _otaCount - 1;
        indexField = (_otaNewProtocol && _otaRespCount > 0)
            ? idx % _otaRespCount : (idx & 0xFF);
        if (_otaNewProtocol && _otaRespCount > 0)
            minAck = idx - _otaRespCount + 1;
        if (minAck < 0 && _otaBoard == 0x23 && _otaNewProtocol && _otaRespCount > 0)
            minAck = 0;
        if (_otaBoard == 0x23 && !(_otaNewProtocol && _otaRespCount > 0))
            minAck = idx;
    }
    NSMutableData *chunk = [NSMutableData dataWithBytes:bytes + off length:len];
    if (_otaBoard == 0x01 && !_otaFast && idx == _otaCount - 1 && len < 128) {
        uint8_t zero = 0;
        while ([chunk length] < 128) [chunk appendBytes:&zero length:1];
    }
    NSData *frame = boardFrame(_otaBoard, 8, indexField, [chunk bytes], [chunk length]);
    if (!needResponse) {
        if (![self sendEncrypted:frame]) { [self otaFail:@"发送固件包失败"]; return; }
        _otaRetry = 0;
        _otaIndex++;
        int percent = _otaIndex * 100 / _otaCount;
        if (percent > 99) percent = 99;
        [self updateProgress:percent index:_otaIndex count:_otaCount channel:@"蓝牙"];
        [self performSelector:@selector(otaWriteStep) withObject:nil afterDelay:0.01];
        return;
    }
    [self request:frame matcher:[self iapMatcher:_otaBoard minAck:minAck]
        timeout:5.0 disconnectOnTimeout:YES
        done:^(NSData *resp, NSString *error) {
            if (error) { [self otaFail:@"等待固件包 ACK 超时"]; return; }
            const uint8_t *f = [resp bytes];
            int st = f[6];
            if (st == 5 && _otaRetry < 3) {
                _otaRetry++;
                if (_otaBoard == 0x23 && [resp length] >= 11) {
                    int acked = le32(f + 7);
                    if (acked >= -1 && acked < _otaCount) _otaIndex = acked + 1;
                }
                [self log:[NSString stringWithFormat:@"[OTA] 设备请求重传（%d/3）", _otaRetry]];
                [self otaWriteStep];
                return;
            }
            if (st != 0) {
                [self otaFail:[NSString stringWithFormat:@"固件包被拒绝 status=%d", st]];
                return;
            }
            _otaRetry = 0;
            _otaIndex++;
            int percent = _otaIndex * 100 / _otaCount;
            if (percent > 99) percent = 99;
            [self updateProgress:percent index:_otaIndex count:_otaCount channel:@"蓝牙"];
            if (_otaBoard == 0x23 && _otaIndex < _otaCount)
                [self performSelector:@selector(otaWriteStep) withObject:nil afterDelay:0.01];
            else
                [self otaWriteStep];
        }];
}
- (void)otaCrcStep {
    uint32_t crc = iapCrc([_otaData bytes], [_otaData length]);
    uint8_t payload[4] = {(uint8_t)crc, (uint8_t)(crc >> 8),
        (uint8_t)(crc >> 16), (uint8_t)(crc >> 24)};
    NSData *frame = boardFrame(_otaBoard, 9, 0, payload, 4);
    [self status:[NSString stringWithFormat:@"%@：校验中…", _otaKind]];
    [self request:frame matcher:[self iapMatcher:_otaBoard minAck:-1]
        timeout:5.0 disconnectOnTimeout:YES
        done:^(NSData *resp, NSString *error) {
            if (error) { [self otaFail:@"IAP CRC 超时"]; return; }
            const uint8_t *f = [resp bytes];
            if (f[6] != 0) {
                [self otaFail:[NSString stringWithFormat:@"IAP CRC 校验失败 status=%d", f[6]]];
                return;
            }
            NSData *reset = boardFrame(_otaBoard, 10, 0, NULL, 0);
            [self sendEncrypted:reset];
            [self performSelector:@selector(otaFinish) withObject:nil afterDelay:1.5];
        }];
}
- (void)otaFinish {
    _otaBusy = NO;
    _busy = NO;
    [self updateProgress:100 index:_otaCount count:_otaCount channel:@"蓝牙"];
    [_progressDetail setText:@"完成 · IAP CRC 已通过"];
    [self status:[NSString stringWithFormat:@"%@ 写入完成，等待仪表重启刷写", _otaKind]];
    [self refresh];
}

// ---------- TFT Wi-Fi OTA ----------
- (void)readWifiRegister:(int)reg length:(int)len timeout:(double)t
    done:(void (^)(NSString *value))done {
    uint8_t payload[1] = {(uint8_t)len};
    NSData *frame = boardFrame(0x23, 1, reg, payload, 1);
    [self request:frame
        matcher:^BOOL(NSData *fr) {
            const uint8_t *f = [fr bytes];
            return [fr length] >= 7 && f[3] == 0x23 && f[4] == 0x3E
                && f[5] == 4 && f[6] == reg;
        }
        timeout:t disconnectOnTimeout:NO
        done:^(NSData *resp, NSString *error) {
            if (error) { done(nil); return; }
            const uint8_t *f = [resp bytes];
            NSUInteger n = [resp length];
            char buf[64]; int bi = 0;
            for (NSUInteger i = 7; i < n && bi < 63; i++) {
                if (f[i] == 0) break;
                buf[bi++] = (char)f[i];
            }
            buf[bi] = '\0';
            done(bi ? [NSString stringWithUTF8String:buf] : nil);
        }];
}
- (void)startWifiOta:(NSData *)data kind:(NSString *)kind {
    if (!_authenticated) { [self status:@"请先完成车辆认证"]; return; }
    if (_otaBusy || _busy) { [self status:@"已有固件操作正在执行"]; return; }
    if (!data || [data length] == 0) { [self status:@"固件校验失败，未写入"]; return; }
    _busy = YES;
    [_otaData release]; _otaData = [data retain];
    [_otaKind release]; _otaKind = [kind retain];
    _otaBoard = 0x23;
    [self refresh];
    [self status:@"正在读取车机 Wi-Fi 信息…"];
    [self readWifiRegister:0xE3 length:0x10 timeout:3.5 done:^(NSString *ssid) {
        if (!ssid) {
            _busy = NO; [self refresh];
            [self status:@"该仪表不支持 Wi-Fi 高速刷写，请改用蓝牙写入"];
            return;
        }
        [_wifiSsid release]; _wifiSsid = [ssid retain];
        [self readWifiRegister:0xEB length:0x08 timeout:3.5 done:^(NSString *pass) {
            [_wifiPass release]; _wifiPass = [pass ? pass : @"" retain];
            // IP register raw bytes need special parse; reuse string path fallback
            [self readWifiIp:^(NSString *ip) {
                [_wifiIp release];
                _wifiIp = [ip ? ip : @"192.168.1.1" retain];
                [self joinHotspotAndRun];
            }];
        }];
    }];
}
- (void)readWifiIp:(void (^)(NSString *ip))done {
    uint8_t payload[1] = {4};
    NSData *frame = boardFrame(0x23, 1, 0xEF, payload, 1);
    [self request:frame
        matcher:^BOOL(NSData *fr) {
            const uint8_t *f = [fr bytes];
            return [fr length] >= 11 && f[3] == 0x23 && f[4] == 0x3E
                && f[5] == 4 && f[6] == 0xEF;
        }
        timeout:2.5 disconnectOnTimeout:NO
        done:^(NSData *resp, NSString *error) {
            if (error) { done(nil); return; }
            const uint8_t *f = [resp bytes] + 7;
            if (f[0] == 0 && f[1] == 0 && f[2] == 0 && f[3] == 0) { done(nil); return; }
            if (f[0] == 192 && f[1] == 168)
                done([NSString stringWithFormat:@"%d.%d.%d.%d", f[0], f[1], f[2], f[3]]);
            else
                done([NSString stringWithFormat:@"%d.%d.%d.%d", f[3], f[2], f[1], f[0]]);
        }];
}
- (void)joinHotspotAndRun {
    [self status:[NSString stringWithFormat:@"正在连接车机热点 %@…", _wifiSsid]];
    NEHotspotConfiguration *cfg = [[[NEHotspotConfiguration alloc]
        initWithSSID:_wifiSsid passphrase:_wifiPass isWEP:NO] autorelease];
    [cfg setJoinOnce:YES];
    [[NEHotspotConfigurationManager sharedManager] applyConfiguration:cfg
        completionHandler:^(NSError *error) {
            if (error && [error code] != 7) { // 7 = already associated
                _busy = NO; [self refresh];
                [self status:@"连接车机热点失败，可改用蓝牙写入"];
                return;
            }
            [self performSelector:@selector(runWifiTcp) withObject:nil afterDelay:0.35];
        }];
}

static void *wifiThreadMain(void *arg);
// BSD sockets + pthread (libSystem)
typedef unsigned int socklen_t;
struct in_addr { uint32_t s_addr; };
struct sockaddr { uint8_t sa_len; uint8_t sa_family; char sa_data[14]; };
struct sockaddr_in {
    uint8_t sin_len; uint8_t sin_family; uint16_t sin_port;
    struct in_addr sin_addr; char sin_zero[8];
};
struct timeval { long tv_sec; int tv_usec; };
extern int socket(int domain, int type, int protocol);
extern int connect(int fd, const struct sockaddr *addr, socklen_t len);
extern long send(int fd, const void *buf, size_t len, int flags);
extern long recv(int fd, void *buf, size_t len, int flags);
extern int close(int fd);
extern int setsockopt(int fd, int level, int name, const void *val, socklen_t len);
extern uint32_t inet_addr(const char *s);
extern int pthread_create(void **thread, const void *attr, void *(*start)(void *), void *arg);
extern int pthread_detach(void *thread);

static BOOL tcpSendAll(int fd, const uint8_t *data, NSUInteger n) {
    NSUInteger off = 0;
    while (off < n) {
        long w = send(fd, data + off, n - off, 0);
        if (w <= 0) return NO;
        off += (NSUInteger)w;
    }
    return YES;
}
static BOOL tcpRecvExact(int fd, uint8_t *data, NSUInteger n) {
    NSUInteger off = 0;
    while (off < n) {
        long r = recv(fd, data + off, n - off, 0);
        if (r <= 0) return NO;
        off += (NSUInteger)r;
    }
    return YES;
}
static BOOL wifiWriteFrame(int fd, int cmd, int index, const uint8_t *payload, NSUInteger n) {
    uint8_t frame[9 + 128];
    frame[0] = 0x5A; frame[1] = 0xA5; frame[2] = (uint8_t)n;
    frame[3] = 0x3E; frame[4] = 0x23; frame[5] = (uint8_t)cmd; frame[6] = (uint8_t)index;
    if (n) memcpy(frame + 7, payload, n);
    int sum = 0;
    for (NSUInteger i = 2; i < 7 + n; i++) sum += frame[i];
    int csum = (~sum) & 0xFFFF;
    frame[7 + n] = (uint8_t)csum;
    frame[8 + n] = (uint8_t)(csum >> 8);
    return tcpSendAll(fd, frame, 9 + n);
}
// returns status or -1; payload copied to out (max 128), *outLen set
static int wifiReadResponse(int fd, uint8_t *out, NSUInteger *outLen) {
    while (YES) {
        uint8_t b;
        // scan sync 5A A5
        int state = 0;
        while (state < 2) {
            if (!tcpRecvExact(fd, &b, 1)) return -1;
            if (state == 0) state = (b == 0x5A) ? 1 : 0;
            else state = (b == 0xA5) ? 2 : (b == 0x5A ? 1 : 0);
        }
        uint8_t lenByte;
        if (!tcpRecvExact(fd, &lenByte, 1)) return -1;
        NSUInteger n = lenByte;
        uint8_t rest[6 + 255];
        if (!tcpRecvExact(fd, rest, 6 + n)) return -1;
        int sum = lenByte;
        for (NSUInteger i = 0; i < 4 + n; i++) sum += rest[i];
        int csum = (~sum) & 0xFFFF;
        int got = rest[4 + n] | (rest[5 + n] << 8);
        if (csum != got) return -2;
        // rest: src dst cmd status payload...
        if (rest[0] != 0x23 || rest[2] != 0x0B) continue;
        if (n > 128) n = 128;
        memcpy(out, rest + 4, n);
        *outLen = n;
        return rest[3];
    }
}
static void setRecvTimeout(int fd, int seconds) {
    struct timeval tv;
    tv.tv_sec = seconds; tv.tv_usec = 0;
    setsockopt(fd, 0xFFFF, 0x1006, &tv, sizeof(tv)); // SOL_SOCKET SO_RCVTIMEO
}

- (void)wifiProgressUpdate {
    [self updateProgress:_wifiPercent index:_wifiIndex count:_wifiCount channel:@"Wi-Fi"];
    if (_wifiStage) [self status:_wifiStage];
}
- (void)wifiFinished {
    _otaBusy = NO;
    _busy = NO;
    if (_wifiSsid)
        [[NEHotspotConfigurationManager sharedManager] removeConfigurationForSSID:_wifiSsid];
    if (_wifiError) {
        [_progressGroup setHidden:YES];
        [self status:[NSString stringWithFormat:@"%@ Wi-Fi 写入失败：%@，可改用蓝牙写入",
            _otaKind, _wifiError]];
    } else {
        [self updateProgress:100 index:_wifiCount count:_wifiCount channel:@"Wi-Fi"];
        [_progressDetail setText:@"完成 · IAP CRC 已通过"];
        [self status:[NSString stringWithFormat:@"%@ 写入完成，等待仪表重启刷写", _otaKind]];
    }
    [self refresh];
}
- (void)runWifiTcp {
    _busy = NO;
    _otaBusy = YES;
    _otaStartAt = [[NSDate date] timeIntervalSince1970];
    [self refresh];
    [self showProgress:_otaKind size:[_otaData length]];
    [self status:@"正在连接车机 Wi-Fi 服务…"];
    void *thread = NULL;
    pthread_create(&thread, NULL, wifiThreadMain, self);
    if (thread) pthread_detach(thread);
}
static void *wifiThreadMain(void *arg) {
    MainVC *vc = (MainVC *)arg;
    [vc retain];
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    [vc wifiTcpRun];
    [pool drain];
    [vc release];
    return NULL;
}
- (void)wifiSetStage:(NSString *)stage percent:(int)percent index:(int)index count:(int)count {
    [_wifiStage release]; _wifiStage = [stage retain];
    _wifiPercent = percent; _wifiIndex = index; _wifiCount = count;
    [self performSelectorOnMainThread:@selector(wifiProgressUpdate) withObject:nil waitUntilDone:NO];
}
- (void)wifiTcpRun {
    const uint8_t *data = [_otaData bytes];
    NSUInteger size = [_otaData length];
    int packetCount = (int)((size + 127) / 128);
    NSString *error = nil;
    int fd = -1;
    for (int attempt = 0; attempt < 3 && fd < 0; attempt++) {
        int s = socket(2, 1, 0); // AF_INET SOCK_STREAM
        if (s < 0) break;
        struct timeval tv; tv.tv_sec = 8; tv.tv_usec = 0;
        setsockopt(s, 0xFFFF, 0x1005, &tv, sizeof(tv)); // SO_SNDTIMEO
        setRecvTimeout(s, 8);
        int one = 1;
        setsockopt(s, 6, 1, &one, sizeof(one)); // TCP_NODELAY
        struct sockaddr_in addr;
        memset(&addr, 0, sizeof(addr));
        addr.sin_len = sizeof(addr);
        addr.sin_family = 2;
        addr.sin_port = (uint16_t)((16868 >> 8) | ((16868 & 0xFF) << 8));
        addr.sin_addr.s_addr = inet_addr([_wifiIp UTF8String]);
        if (connect(s, (struct sockaddr *)&addr, sizeof(addr)) == 0) fd = s;
        else { close(s); usleep(400000); }
    }
    if (fd < 0) {
        error = @"TCP 连接失败";
        goto done;
    }
    {
        [self wifiSetStage:@"Wi-Fi 已连接，准备 IAP BEGIN…" percent:0 index:0 count:packetCount];
        uint8_t beginPayload[20];
        beginPayload[0] = (uint8_t)size; beginPayload[1] = (uint8_t)(size >> 8);
        beginPayload[2] = (uint8_t)(size >> 16); beginPayload[3] = (uint8_t)(size >> 24);
        md5(data, size, beginPayload + 4);
        setRecvTimeout(fd, 8);
        if (!wifiWriteFrame(fd, 0x07, 0, beginPayload, 20)) { error = @"发送 BEGIN 失败"; goto done; }
        uint8_t resp[128]; NSUInteger respLen = 0;
        int st = wifiReadResponse(fd, resp, &respLen);
        if (st != 0) { error = @"IAP BEGIN 被拒绝或超时"; goto done; }
        int window = 128;
        if (respLen >= 3) {
            int w = le16u(resp + 1);
            if (w >= 1 && w <= 255) window = w;
        }
        int resume = respLen >= 7 ? le32(resp + 3) : -1;
        int packetIndex = resume + 1;
        if (packetIndex < 0 || packetIndex > packetCount) {
            error = @"断点续传索引非法";
            goto done;
        }
        setRecvTimeout(fd, 10);
        int retries = 0;
        double lastProgress = 0;
        while (packetIndex < packetCount) {
            int windowEnd = ((packetIndex / window) + 1) * window - 1;
            if (windowEnd > packetCount - 1) windowEnd = packetCount - 1;
            BOOL sentOk = YES;
            for (int i = packetIndex; i <= windowEnd; i++) {
                NSUInteger off = (NSUInteger)i * 128;
                NSUInteger len = size - off < 128 ? size - off : 128;
                if (!wifiWriteFrame(fd, 0x08, i % window, data + off, len)) {
                    sentOk = NO; break;
                }
            }
            if (!sentOk) { error = @"发送固件包失败"; goto done; }
            st = wifiReadResponse(fd, resp, &respLen);
            if (st == 0) {
                retries = 0;
                packetIndex = windowEnd + 1;
                int percent = packetIndex * 100 / packetCount;
                if (percent > 99) percent = 99;
                double now = [[NSDate date] timeIntervalSince1970];
                if (now - lastProgress > 0.08 || packetIndex >= packetCount) {
                    lastProgress = now;
                    [self wifiSetStage:nil percent:percent index:packetIndex count:packetCount];
                }
            } else if (st == 5 && retries < 5) {
                retries++;
                int acked = respLen >= 4 ? le32(resp) : windowEnd;
                if (acked >= -1 && acked < packetCount) packetIndex = acked + 1;
            } else {
                error = @"固件包被拒绝或超时";
                goto done;
            }
        }
        [self wifiSetStage:@"校验中…" percent:99 index:packetCount count:packetCount];
        uint32_t crc = iapCrc(data, size);
        uint8_t crcPayload[4] = {(uint8_t)crc, (uint8_t)(crc >> 8),
            (uint8_t)(crc >> 16), (uint8_t)(crc >> 24)};
        setRecvTimeout(fd, 20);
        if (!wifiWriteFrame(fd, 0x09, 0, crcPayload, 4)) { error = @"发送校验失败"; goto done; }
        st = wifiReadResponse(fd, resp, &respLen);
        if (st != 0) { error = @"IAP CRC 校验失败"; goto done; }
        wifiWriteFrame(fd, 0x0A, 0, NULL, 0);
        usleep(600000);
    }
done:
    if (fd >= 0) close(fd);
    [_wifiError release]; _wifiError = [error retain];
    _wifiCount = packetCount;
    [self performSelectorOnMainThread:@selector(wifiFinished) withObject:nil waitUntilDone:NO];
}
@end

@interface AppDelegate : NSObject {
    UIWindow *_window;
}
@end
@implementation AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    _window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    MainVC *vc = [[MainVC alloc] init];
    [_window setRootViewController:vc];
    [_window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char **argv) {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    int rc = UIApplicationMain(argc, argv, nil, @"AppDelegate");
    [pool drain];
    return rc;
}
