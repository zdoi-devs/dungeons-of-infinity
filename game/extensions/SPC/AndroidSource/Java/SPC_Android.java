// SPDX-License-Identifier: MIT
// Copyright (c) 2026 mysterypaint
package ${YYAndroidPackageName};

import com.mysterypaint.spc.SPCNative;
import java.nio.ByteBuffer;
import java.nio.charset.Charset;

// GameMaker creates one of these and calls the extension's functions as
// methods. The class name is entered in the extension (SPC.yy).
public class SPC_Android {
    public double __spc_native_load(ByteBuffer file, double size, double loop) { return SPCNative.load(file, size, loop); }
    public double __spc_native_unload() { return SPCNative.unload(); }
    public double __spc_native_start_at(double kind, double a, double b) { return SPCNative.startAt(kind, a, b); }
    public double __spc_native_start_tick() { return SPCNative.startTick(); }
    public double __spc_native_render(ByteBuffer out, double frames) { return SPCNative.render(out, frames); }
    public double __spc_native_output(double command, double a, double b) { return SPCNative.output(command, a, b); }
    public double __spc_native_sfx_play(ByteBuffer file, double size, double channel, double gain) { return SPCNative.sfxPlay(file, size, channel, gain); }
    public double __spc_native_sfx_stop(double effect) { return SPCNative.sfxStop(effect); }
    public double __spc_native_sfx_playing(double effect) { return SPCNative.sfxPlaying(effect); }
    public double __spc_native_sfx_set(double effect, double setting, double value) { return SPCNative.sfxSet(effect, setting, value); }
    public double __spc_native_sfx_set_gain(double db) { return SPCNative.sfxSetGain(db); }
    public double __spc_native_set_echo(double level) { return SPCNative.setEcho(level); }
    public double __spc_native_set_echo_param(double setting, double value, double enabled) { return SPCNative.setEchoParam(setting, value, enabled); }
    public double __spc_native_echo_param(double setting) { return SPCNative.echoParam(setting); }
    public double __spc_native_set_channel_mute(double channel, double muted) { return SPCNative.setChannelMute(channel, muted); }
    public double __spc_native_monitor(ByteBuffer out, double offset) { return SPCNative.monitor(out, offset); }
    public double __spc_native_set_gain(double db) { return SPCNative.setGain(db); }
    public double __spc_native_set_normalize(double enabled, double target) { return SPCNative.setNormalize(enabled, target); }
    public double __spc_native_ready() { return SPCNative.ready(); }
    public double __spc_native_normalize_db() { return SPCNative.normalizeDb(); }
    public double __spc_native_info_load(ByteBuffer file, double size) { return SPCNative.infoLoad(file, size); }
    public String __spc_native_info_string(double field) { return new String(SPCNative.infoString(field), Charset.forName("UTF-8")); }
    public double __spc_native_info_real(double field) { return SPCNative.infoReal(field); }
    // Only used on the web.
    public double __spc_native_web_rate() { return 0; }
    public String __spc_native_web_fetch(double what) { return ""; }
}
