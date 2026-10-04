import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

//! An analog chronograph: hour and minute hands, and while the watch is awake
//! a signal-yellow seconds hand, over three gauges, the registers of a
//! chronograph. At 9 o'clock, heart rate, the arc showing how hard the heart
//! is working; at 3, the day's steps against their goal; at 6, the battery.
//! The date curves round the top of the dial and VO2 max round the bottom.
//!
//! Laid out for the Forerunner 165's 390 pixels. Text is in the watch's own
//! Roboto Condensed, which it can draw at any size and round a curve.
class DialFaceView extends WatchUi.WatchFace {
    const CX = 195;
    const CY = 195;
    const TICK_OUTER = 189;
    const MINUTE_TICK_INNER = 182;
    const HOUR_TICK_INNER = 167;
    const GAUGE_OFFSET = 82;
    const GAUGE_RADIUS = 40;
    const GAUGE_PEN = 4;
    const CURVE_RADIUS = 150;

    const INK = 0xF2F0EA;    // hands, hour marks, readings
    const GREY = 0x8A8D93;   // labels, the date
    const TRACK = 0x4A4D52;  // minute marks
    const DIM = 0x2A2C30;    // the gauges' empty arcs
    const SIGNAL = 0xFFC21A; // the seconds hand and the steps
    const HEART = 0xFF453A;
    const GREEN = 0x4ADE80;

    //! A gauge's arc: 270 degrees clockwise from 7:30 round to 4:30, leaving
    //! the bottom open for its label. Degrees as drawArc takes them.
    const GAUGE_START = 225;
    const GAUGE_SWEEP = 270;

    private var _value as VectorFont;
    private var _smallValue as VectorFont;
    private var _label as VectorFont;
    private var _curved as VectorFont;
    private var _checker as BitmapResource;
    private var _awake as Boolean = true;

    function initialize() {
        WatchFace.initialize();
        _value = font(30);
        _smallValue = font(24);
        _label = font(14);
        _curved = font(19);
        _checker = WatchUi.loadResource(Rez.Drawables.Checker) as BitmapResource;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        var settings = System.getDeviceSettings();
        var clock = System.getClockTime();
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var date = Format.date(today.day_of_week as Number, today.day as Number, today.month as Number);

        if (!_awake && settings.requiresBurnInProtection) {
            drawAlwaysOn(dc, clock, date);
            return;
        }
        drawMarks(dc);
        curve(dc, date, 90, Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE, GREY);
        curve(dc, "VO2 MAX " + Format.reading(Readings.vo2Max()), 270, Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE, GREY);
        drawHeartGauge(dc, CX - GAUGE_OFFSET, CY);
        drawStepsGauge(dc, CX + GAUGE_OFFSET, CY);
        drawBatteryGauge(dc, CX, CY + GAUGE_OFFSET);
        drawHands(dc, clock, INK, true);
        if (_awake) {
            drawSecondHand(dc, clock.sec);
        }
    }

    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _awake = true;
        WatchUi.requestUpdate();
    }

    //! Roboto Condensed Bold, or the watch's plain Roboto if it hasn't that.
    private function font(size as Number) as VectorFont {
        return Graphics.getVectorFont({:face => ["RobotoCondensedBold", "RobotoRegular"], :size => size}) as VectorFont;
    }

    //! The minute track round the edge, a longer mark every five minutes and
    //! two at 12.
    private function drawMarks(dc as Dc) as Void {
        for (var i = 0; i < 60; i++) {
            var angle = i * Math.PI / 30;
            if (i == 0) {
                dc.setColor(INK, Graphics.COLOR_TRANSPARENT);
                bar(dc, angle - 0.022, HOUR_TICK_INNER, TICK_OUTER, 4);
                bar(dc, angle + 0.022, HOUR_TICK_INNER, TICK_OUTER, 4);
            } else if (i % 5 == 0) {
                dc.setColor(INK, Graphics.COLOR_TRANSPARENT);
                bar(dc, angle, HOUR_TICK_INNER, TICK_OUTER, 5);
            } else {
                dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
                bar(dc, angle, MINUTE_TICK_INNER, TICK_OUTER, 2);
            }
        }
    }

    //! Heart rate, the arc how far it is from resting to maximum.
    private function drawHeartGauge(dc as Dc, cx as Number, cy as Number) as Void {
        var heartRate = Readings.heartRate();
        var resting = Readings.restingHeartRate();
        var fraction = heartRate != null && resting != null ? Format.reserve(heartRate, resting, Readings.maxHeartRate()) : 0.0;
        gauge(dc, cx, cy, fraction, HEART, Format.reading(heartRate), heartRate != null ? INK : DIM, "BPM");
    }

    //! The day's steps, the arc how far they are toward the goal. The steps
    //! turn yellow when it's reached.
    private function drawStepsGauge(dc as Dc, cx as Number, cy as Number) as Void {
        var steps = Readings.steps();
        var goal = Readings.stepGoal();
        var fraction = Format.progress(steps, goal);
        gauge(dc, cx, cy, fraction, SIGNAL, steps.toString(), fraction >= 1.0 ? SIGNAL : INK, "STEPS");
    }

    //! The battery: white, red at 15% and under, green while it charges.
    private function drawBatteryGauge(dc as Dc, cx as Number, cy as Number) as Void {
        var percent = Readings.battery();
        var colour = Readings.charging() ? GREEN : percent <= 15 ? HEART : INK;
        gauge(dc, cx, cy, percent / 100.0, colour, percent.toString(), INK, "BATT %");
    }

    //! A gauge: its empty arc, `fraction` of it lit in `colour`, the reading in
    //! the middle and the label in the opening at the bottom.
    private function gauge(dc as Dc, cx as Number, cy as Number, fraction as Float, colour as Number,
                           reading as String, readingColour as Number, label as String) as Void {
        dc.setPenWidth(GAUGE_PEN);
        dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, GAUGE_RADIUS, Graphics.ARC_CLOCKWISE, GAUGE_START, GAUGE_START - GAUGE_SWEEP);
        var sweep = (GAUGE_SWEEP * fraction).toNumber();
        if (sweep > 0) {
            dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, GAUGE_RADIUS, Graphics.ARC_CLOCKWISE, GAUGE_START, GAUGE_START - sweep);
        }
        dc.setPenWidth(1);

        // The reading as big as fits inside the arc
        var font = dc.getTextWidthInPixels(reading, _value) <= 2 * (GAUGE_RADIUS - GAUGE_PEN) - 6 ? _value : _smallValue;
        dc.setColor(readingColour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 3, font, reading, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(GREY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + GAUGE_RADIUS - 8, _label, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Text round the inside of the dial, centred at `angle` (degrees
    //! anticlockwise from 3 o'clock).
    private function curve(dc as Dc, text as String, angle as Number, direction as Graphics.RadialTextDirection, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawRadialText(CX, CY, _curved, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER, angle, CURVE_RADIUS, direction);
    }

    //! The hour and minute hands, outlined in black to stand off the gauges
    //! when `outlined`, with a cap over where they meet.
    private function drawHands(dc as Dc, clock as System.ClockTime, colour as Number, outlined as Boolean) as Void {
        var minutes = clock.min + clock.sec / 60.0;
        var hourAngle = ((clock.hour % 12) + minutes / 60.0) * Math.PI / 6;
        var minuteAngle = minutes * Math.PI / 30;
        if (outlined) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            bar(dc, hourAngle, -16, 98, 13);
            bar(dc, minuteAngle, -16, 156, 11);
        }
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        bar(dc, hourAngle, -14, 96, 9);
        bar(dc, minuteAngle, -14, 154, 7);
        dc.fillCircle(CX, CY, 7);
    }

    private function drawSecondHand(dc as Dc, second as Number) as Void {
        var angle = second * Math.PI / 30;
        dc.setColor(SIGNAL, Graphics.COLOR_TRANSPARENT);
        bar(dc, angle, -30, 164, 2.5);
        dc.fillCircle(CX, CY, 4.5);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(CX, CY, 1.5);
    }

    //! A bar along the line from the centre at `angle` (radians clockwise from
    //! 12), from `from` out to `to` (negative is behind the centre), `width`
    //! wide: a hand, or a mark on the dial.
    private function bar(dc as Dc, angle as Float, from as Numeric, to as Numeric, width as Numeric) as Void {
        var s = Math.sin(angle);
        var c = Math.cos(angle);
        var w = width / 2.0;
        dc.fillPolygon([
            [CX + from * s - w * c, CY - from * c - w * s],
            [CX + to * s - w * c, CY - to * c - w * s],
            [CX + to * s + w * c, CY - to * c + w * s],
            [CX + from * s + w * c, CY - from * c + w * s]
        ] as Array<Graphics.Point2D>);
    }

    //! Always on, the screen may light a tenth of its pixels at most, and no
    //! pixel for more than three minutes running, or it's switched off. The
    //! hour hand turns half a degree a minute, so some of its pixels would be
    //! lit for an hour. So the dial's drawn plainly (the hour marks, the
    //! hands, the date) and then half of it blacked out by a checkerboard,
    //! moved a pixel across every minute: a pixel lit one minute is black the
    //! next, whatever's drawn.
    private function drawAlwaysOn(dc as Dc, clock as System.ClockTime, date as String) as Void {
        for (var hour = 0; hour < 12; hour++) {
            dc.setColor(GREY, Graphics.COLOR_TRANSPARENT);
            bar(dc, hour * Math.PI / 6, HOUR_TICK_INNER, TICK_OUTER, 4);
        }
        curve(dc, date, 90, Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE, GREY);
        drawHands(dc, clock, GREY, false);
        dc.drawBitmap(clock.min % 2 - 1, -1, _checker);
    }
}
