// SPDX-License-Identifier: MIT
// Copyright (c) 2026 mysterypaint
package com.mysterypaint.spc;

import java.nio.ByteBuffer;

// The functions in libSPC.so. Its android.cpp refers to this class by name.
public class SPCNative {
    static { System.loadLibrary("SPC"); }

    public static native double load(ByteBuffer file, double size, double loop);
    public static native double unload();
    public static native double startAt(double kind, double a, double b);
    public static native double startTick();
    public static native double render(ByteBuffer out, double frames);
    public static native double output(double command, double a, double b);
    public static native double sfxPlay(ByteBuffer file, double size, double channel, double gain);
    public static native double sfxStop(double effect);
    public static native double sfxPlaying(double effect);
    public static native double sfxSet(double effect, double setting, double value);
    public static native double sfxSetGain(double db);
    public static native double setEcho(double level);
    public static native double setEchoParam(double setting, double value, double enabled);
    public static native double echoParam(double setting);
    public static native double setChannelMute(double channel, double muted);
    public static native double monitor(ByteBuffer out, double offset);
    public static native double setGain(double db);
    public static native double setNormalize(double enabled, double target);
    public static native double ready();
    public static native double normalizeDb();
    public static native double infoLoad(ByteBuffer file, double size);
    public static native byte[] infoString(double field); // UTF-8
    public static native double infoReal(double field);
}
