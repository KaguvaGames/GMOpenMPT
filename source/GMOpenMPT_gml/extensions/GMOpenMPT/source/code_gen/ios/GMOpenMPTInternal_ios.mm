// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMOpenMPTInternal_ios.h"
#import "native/GMOpenMPTInternal_exports.h"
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

@implementation GMOpenMPTInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMOpenMPTInternal class];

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

- (char*)__EXT_NATIVE__openmpt_get_version
{
    return __EXT_NATIVE__openmpt_get_version();
}
- (char*)__EXT_NATIVE__openmpt_library_version
{
    return __EXT_NATIVE__openmpt_library_version();
}
- (double)__EXT_NATIVE__openmpt_is_ready
{
    return __EXT_NATIVE__openmpt_is_ready();
}
- (double)__EXT_NATIVE__openmpt_preferred_rate
{
    return __EXT_NATIVE__openmpt_preferred_rate();
}
- (char*)__EXT_NATIVE__openmpt_last_error
{
    return __EXT_NATIVE__openmpt_last_error();
}
- (char*)__EXT_NATIVE__openmpt_extensions
{
    return __EXT_NATIVE__openmpt_extensions();
}
- (double)__EXT_NATIVE__openmpt_shutdown
{
    return __EXT_NATIVE__openmpt_shutdown();
}
- (double)__EXT_NATIVE__openmpt_probe:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_probe(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_free:(double)song
{
    return __EXT_NATIVE__openmpt_free(song);
}
- (double)__EXT_NATIVE__openmpt_exists:(double)song
{
    return __EXT_NATIVE__openmpt_exists(song);
}
- (double)__EXT_NATIVE__openmpt_count
{
    return __EXT_NATIVE__openmpt_count();
}
- (double)__EXT_NATIVE__openmpt_get_info:(double)song arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__openmpt_get_info(song, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__openmpt_get_message:(double)song
{
    return __EXT_NATIVE__openmpt_get_message(song);
}
- (char*)__EXT_NATIVE__openmpt_get_warnings:(double)song
{
    return __EXT_NATIVE__openmpt_get_warnings(song);
}
- (char*)__EXT_NATIVE__openmpt_get_name:(double)song arg1:(double)kind arg2:(double)index
{
    return __EXT_NATIVE__openmpt_get_name(song, kind, index);
}
- (double)__EXT_NATIVE__openmpt_find_name:(double)song arg1:(double)kind arg2:(char*)name
{
    return __EXT_NATIVE__openmpt_find_name(song, kind, name);
}
- (double)__EXT_NATIVE__openmpt_select_subsong:(double)song arg1:(double)subsong
{
    return __EXT_NATIVE__openmpt_select_subsong(song, subsong);
}
- (double)__EXT_NATIVE__openmpt_order_pattern:(double)song arg1:(double)order
{
    return __EXT_NATIVE__openmpt_order_pattern(song, order);
}
- (double)__EXT_NATIVE__openmpt_pattern_rows:(double)song arg1:(double)pattern
{
    return __EXT_NATIVE__openmpt_pattern_rows(song, pattern);
}
- (double)__EXT_NATIVE__openmpt_get_cell:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__openmpt_get_cell(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__openmpt_pattern_text:(double)song arg1:(double)pattern
{
    return __EXT_NATIVE__openmpt_pattern_text(song, pattern);
}
- (double)__EXT_NATIVE__openmpt_time_at:(double)song arg1:(double)order arg2:(double)row
{
    return __EXT_NATIVE__openmpt_time_at(song, order, row);
}
- (double)__EXT_NATIVE__openmpt_set_option:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_set_option(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_get_option:(double)song arg1:(double)option
{
    return __EXT_NATIVE__openmpt_get_option(song, option);
}
- (double)__EXT_NATIVE__openmpt_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_render(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_sync:(double)song arg1:(double)frames
{
    return __EXT_NATIVE__openmpt_sync(song, frames);
}
- (double)__EXT_NATIVE__openmpt_drop_pending:(double)song
{
    return __EXT_NATIVE__openmpt_drop_pending(song);
}
- (double)__EXT_NATIVE__openmpt_on_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_on_event(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_get_state:(double)song arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__openmpt_get_state(song, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_seek:(double)song arg1:(double)seconds
{
    return __EXT_NATIVE__openmpt_seek(song, seconds);
}
- (double)__EXT_NATIVE__openmpt_seek_order:(double)song arg1:(double)order arg2:(double)row
{
    return __EXT_NATIVE__openmpt_seek_order(song, order, row);
}
- (double)__EXT_NATIVE__openmpt_jump:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_jump(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_channel_volume:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_channel_volume(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_channel_mute:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_channel_mute(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_channel_pan:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_channel_pan(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_get_channel:(double)song arg1:(double)channel arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__openmpt_get_channel(song, channel, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_channel_level:(double)song arg1:(double)channel
{
    return __EXT_NATIVE__openmpt_channel_level(song, channel);
}
- (double)__EXT_NATIVE__openmpt_get_levels:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_get_levels(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_instrument_volume:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_instrument_volume(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_instrument_mute:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_instrument_mute(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_instrument_pan:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_instrument_pan(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_get_instrument:(double)song arg1:(double)instrument arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__openmpt_get_instrument(song, instrument, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_note_play:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_note_play(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__openmpt_note_set:(double)song arg1:(double)id arg2:(double)volume arg3:(double)pan arg4:(double)semitones
{
    return __EXT_NATIVE__openmpt_note_set(song, id, volume, pan, semitones);
}
- (double)__EXT_NATIVE__openmpt_note_off:(double)song arg1:(double)id
{
    return __EXT_NATIVE__openmpt_note_off(song, id);
}
- (double)__EXT_NATIVE__openmpt_note_fade:(double)song arg1:(double)id
{
    return __EXT_NATIVE__openmpt_note_fade(song, id);
}
- (double)__EXT_NATIVE__openmpt_note_stop:(double)song arg1:(double)id
{
    return __EXT_NATIVE__openmpt_note_stop(song, id);
}
- (double)__EXT_NATIVE__openmpt_note_playing:(double)song arg1:(double)id
{
    return __EXT_NATIVE__openmpt_note_playing(song, id);
}
- (double)__EXT_NATIVE__openmpt_note_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__openmpt_note_render(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMOpenMPT_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMOpenMPT_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMOpenMPT_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMOpenMPT_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

