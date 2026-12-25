// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMBigNumInternal_ios.h"
#import "native/GMBigNumInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMBigNumInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMBigNumInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE____bignum_native_version
{
    return __EXT_NATIVE____bignum_native_version();
}
- (double)__EXT_NATIVE____bignum_native_ready
{
    return __EXT_NATIVE____bignum_native_ready();
}
- (char*)__EXT_NATIVE____bignum_native_last_error
{
    return __EXT_NATIVE____bignum_native_last_error();
}
- (char*)__EXT_NATIVE____bignum_native_parse:(char*)a
{
    return __EXT_NATIVE____bignum_native_parse(a);
}
- (char*)__EXT_NATIVE____bignum_native_add:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_add(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_sub:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_sub(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_mul:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_mul(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_div:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_div(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_mod:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_mod(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_pow:(char*)a arg1:(double)p
{
    return __EXT_NATIVE____bignum_native_pow(a, p);
}
- (char*)__EXT_NATIVE____bignum_native_sqrt:(char*)a
{
    return __EXT_NATIVE____bignum_native_sqrt(a);
}
- (char*)__EXT_NATIVE____bignum_native_gcd:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_gcd(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_factorial:(double)n
{
    return __EXT_NATIVE____bignum_native_factorial(n);
}
- (double)__EXT_NATIVE____bignum_native_cmp:(char*)a arg1:(char*)b
{
    return __EXT_NATIVE____bignum_native_cmp(a, b);
}
- (char*)__EXT_NATIVE____bignum_native_format:(char*)a arg1:(char*)sep
{
    return __EXT_NATIVE____bignum_native_format(a, sep);
}
- (double)__EXT_NATIVE____bignum_native_digits:(char*)a
{
    return __EXT_NATIVE____bignum_native_digits(a);
}
@end

