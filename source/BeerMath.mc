import Toybox.Lang;
import Toybox.Math;

//! Pure conversions: the raw (unrounded) beer count to what the field shows, and
//! a drink's label to the name it records.
module BeerMath {

    //! The count as displayed, and stored as the session total, for a rounding mode.
    function displayValue(raw as Float, rounding as Number) as Float {
        if (rounding == BeerSettings.ROUND_NEAREST) {
            return Math.round(raw).toFloat();
        } else if (rounding == BeerSettings.ROUND_UP) {
            return Math.ceil(raw).toFloat();
        } else if (rounding == BeerSettings.ROUND_EXACT) {
            // Truncate rather than round, so "3.0" never shows before beer 3 is earned.
            return Math.floor(raw * 10.0f + 0.0001f).toFloat() / 10.0f;
        }
        return Math.floor(raw).toFloat();
    }

    function countText(raw as Float, rounding as Number) as String {
        var v = displayValue(raw, rounding);
        return rounding == BeerSettings.ROUND_EXACT ? v.format("%.1f") : v.toNumber().format("%d");
    }

    //! Progress toward the next whole beer, 0..1: how full the vessel is drawn.
    function fillFraction(raw as Float) as Float {
        var f = raw - Math.floor(raw).toFloat();
        return f < 0.0f ? 0.0f : (f > 1.0f ? 1.0f : f);
    }

    //! A drink's name from its settings label, without a vessel in parentheses: "Beer
    //! (mug)" and "Beer (bottle)" both give "Beer".
    function drinkName(label as String) as String {
        var end = label.find(" (");
        return end == null ? label : label.substring(0, end) as String;
    }

    //! The longest start of `text` that takes at most `maxBytes` bytes of UTF-8,
    //! without splitting a character.
    function fitText(text as String, maxBytes as Number) as String {
        var chars = text.toCharArray();
        var bytes = 0;
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i].toNumber();
            bytes += c < 0x80 ? 1 : (c < 0x800 ? 2 : (c < 0x10000 ? 3 : 4));
            if (bytes > maxBytes) {
                return text.substring(0, i) as String;
            }
        }
        return text;
    }
}
