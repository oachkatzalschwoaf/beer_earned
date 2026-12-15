import Toybox.Application;
import Toybox.Lang;

//! Property keys, option values and the validated settings snapshot shared by
//! the data field, the on-device settings menu and the alert view.
//!
//! Every key must also exist in resources/properties.xml (default value) and
//! resources/settings.xml (Garmin Connect UI).
module BeerSettings {

    const KEY_DRINK = "drink";
    const KEY_CUSTOM_CALORIES = "useCustomCalories";
    const KEY_CALORIES = "caloriesPerBeer";  // only counts with KEY_CUSTOM_CALORIES
    const KEY_CUSTOM_NAME = "useCustomName"; // phone only, like KEY_NAME
    const KEY_NAME = "customName";           // only recorded with KEY_CUSTOM_NAME
    const KEY_ROUNDING = "roundingMode";
    const KEY_BACKGROUND = "background";
    const KEY_TALLY = "showTally";           // whole drinks as small vessels beside the big one
    const KEY_POPUP = "alertPopup";
    const KEY_VIBRATE = "alertVibrate";
    const KEY_TONE = "alertTone";

    // Settings of the releases before 1.2.0, only read once to pick the drink.
    const KEY_OLD_STYLE = "beerStyle";  // 0 Pils, 1 Hefeweizen, 2 Amber, 3 Red Ale, 4 Stout
    const KEY_OLD_SHAPE = "glassShape"; // 0 Mug, 1 Weizen, 2 Pint, 3 Bottle

    // Application.Storage keys. STORED_LAYOUT holds the settings layout the install has
    // been moved to, LAYOUT since 1.5.0. Before, 1.2.0 to 1.4.0 kept the drink and the
    // calories as last seen; migrate() reads and deletes them.
    const STORED_LAYOUT = "layout";
    const LAYOUT = 2;
    const SEEN_DRINK = "seenDrink";
    const SEEN_CALORIES = "seenCalories";

    // Released values never change: a new drink takes the next free value and its
    // place in drinkOrder().
    enum {
        DRINK_MUG = 0,       // beer in a handled mug
        DRINK_PILS = 1,
        DRINK_WHEAT = 2,
        DRINK_BOTTLE = 3,    // beer in a bottle
        DRINK_STOUT = 4,
        DRINK_COLA = 5,
        DRINK_SPEZI = 6,     // cola with orange soda, in a labelled bottle
        DRINK_HERBAL = 7,    // herbal soda
        DRINK_WHEAT_FREE = 8, // alcohol-free wheat beer
        DRINK_DARK = 9        // dark lager in the handled mug
    }
    const DRINK_COUNT = 10;

    // Vessels. No brand logos or copied label artwork.
    enum {
        SHAPE_MUG = 0,        // handled mug / stein
        SHAPE_WEIZEN = 1,     // tall curved wheat-beer glass
        SHAPE_PINT = 2,       // tapered pint glass
        SHAPE_BOTTLE = 3,     // stubby bottle
        SHAPE_COLA_BOTTLE = 4 // waisted soda bottle
    }

    // What a drink brings along, both indexed by DRINK_*: its vessel, and its preset
    // kcal, which count unless the user sets their own. The presets assume 0.5 l of the
    // beers (not Pilsner and stout) and of Spezi, else 0.33 l; README.md, STORE.md and
    // the Drink*Kcal strings (the phone's drink list) name them.
    const DRINK_SHAPES = [SHAPE_MUG, SHAPE_PINT, SHAPE_WEIZEN, SHAPE_BOTTLE, SHAPE_PINT,
        SHAPE_COLA_BOTTLE, SHAPE_BOTTLE, SHAPE_BOTTLE, SHAPE_WEIZEN, SHAPE_MUG] as Array<Number>;
    const DRINK_CALORIES = [210.0f, 140.0f, 215.0f, 210.0f, 115.0f,
        139.0f, 200.0f, 109.0f, 160.0f, 220.0f] as Array<Float>;

    enum {
        BG_AUTO = 0, // follow the activity's own background colour
        BG_BLACK = 1,
        BG_WHITE = 2
    }
    const BG_COUNT = 3;

    enum {
        ROUND_DOWN = 0,    // whole drinks, only once fully earned
        ROUND_NEAREST = 1,
        ROUND_UP = 2,
        ROUND_EXACT = 3    // one decimal, truncated
    }
    const ROUNDING_COUNT = 4;

    // Range of the calories per drink.
    const MIN_CALORIES = 10;
    const MAX_CALORIES = 5000;

    class Config {
        var drink as Number = DRINK_MUG;
        var customCalories as Boolean = false;
        var caloriesPerBeer as Float = 210.0f; // what counts: the user's own or the drink's preset
        var name as String? = null;            // the user's own name for the drink, or null
        var rounding as Number = ROUND_EXACT;
        var background as Number = BG_AUTO;
        var tally as Boolean = true;
        var alertPopup as Boolean = true;
        var alertVibrate as Boolean = false;
        var alertTone as Boolean = false;

        function initialize() {
            load();
        }

        // Re-read all properties, falling back to defaults for missing or out-of-range values.
        function load() as Void {
            drink = readNumber(KEY_DRINK, DRINK_MUG, DRINK_COUNT);
            customCalories = readBool(KEY_CUSTOM_CALORIES, false);
            caloriesPerBeer = customCalories ? readCalories(drink) : DRINK_CALORIES[drink];
            name = null;
            if (readBool(KEY_CUSTOM_NAME, false)) {
                var v = Application.Properties.getValue(KEY_NAME);
                if (v instanceof String && v.length() > 0) {
                    name = v;
                }
            }
            rounding = readNumber(KEY_ROUNDING, ROUND_EXACT, ROUNDING_COUNT);
            background = readNumber(KEY_BACKGROUND, BG_AUTO, BG_COUNT);
            tally = readBool(KEY_TALLY, true);
            alertPopup = readBool(KEY_POPUP, true);
            alertVibrate = readBool(KEY_VIBRATE, false);
            alertTone = readBool(KEY_TONE, false);
        }
    }

    //! Move the settings of an older release to the 1.5.0 layout, once; call it before
    //! the first Config. Before 1.5.0 a drink change copied the drink's preset into the
    //! calories. Calories that are no preset were set by hand and now become the user's
    //! own; presets give way to the new ones. An update from 1.1.0 or older first picks
    //! the drink from the beer and glass settings.
    //! Not part of Config.load() to keep the call stack shallow.
    function migrate() as Void {
        var layout = Application.Storage.getValue(STORED_LAYOUT);
        if (layout instanceof Number && layout >= LAYOUT) {
            return;
        }
        // Cast: equals() on the untyped storage values doesn't compile for older devices.
        var seen = Application.Storage.getValue(SEEN_DRINK) as Number?;
        var drink = readNumber(KEY_DRINK, DRINK_MUG, DRINK_COUNT);
        if (seen == null && drink == DRINK_MUG) {
            drink = upgradedDrink(); // still the mug on a fresh install
            if (drink != DRINK_MUG) {
                Application.Properties.setValue(KEY_DRINK, drink);
            }
        }
        // Already ticked: set in the phone app before this first run.
        if (!readBool(KEY_CUSTOM_CALORIES, false)) {
            // The presets of 1.2.0 (also those of 1.3.0) and of 1.4.0, a pair per drink.
            // Local, so the array only exists during the move.
            var old = [150.0f, 210.0f, 140.0f, 140.0f, 150.0f, 142.0f, 140.0f, 200.0f,
                150.0f, 115.0f, 139.0f, 139.0f, 132.0f, 200.0f, 109.0f, 109.0f] as Array<Float>;
            var cal = readCalories(drink);
            var preset = cal == DRINK_CALORIES[drink];
            if (2 * drink < old.size()) {
                preset = preset || cal == old[2 * drink] || cal == old[2 * drink + 1];
            }
            if (seen == null) {
                // Never seen by 1.2.0 or later: 150 kcal was the default before 1.4.0, 210 since.
                preset = preset || cal == 150.0f || cal == 210.0f;
            } else if (seen != drink) {
                // A drink chosen on the phone since the last run, the calories untouched.
                var seenCalories = Application.Storage.getValue(SEEN_CALORIES) as Float?;
                preset = preset || cal == seenCalories;
            }
            if (!preset) {
                Application.Properties.setValue(KEY_CUSTOM_CALORIES, true);
            }
        }
        Application.Storage.setValue(STORED_LAYOUT, LAYOUT);
        Application.Storage.deleteValue(SEEN_DRINK);
        Application.Storage.deleteValue(SEEN_CALORIES);
    }

    // The drink closest to the beer and glass chosen before 1.2.0.
    function upgradedDrink() as Number {
        var style = readNumber(KEY_OLD_STYLE, 2, 5);
        var shape = readNumber(KEY_OLD_SHAPE, 0, 4);
        if (shape == SHAPE_WEIZEN) {
            return DRINK_WHEAT;
        } else if (shape == SHAPE_BOTTLE) {
            return DRINK_BOTTLE;
        } else if (style == 4 || (shape == SHAPE_PINT && style == 3)) {
            return DRINK_STOUT; // the dark ones
        }
        return shape == SHAPE_PINT ? DRINK_PILS : DRINK_MUG;
    }

    //! The order both drink lists show, the beers first; settings.xml lists its entries
    //! the same way. A function, so the array only exists while the list is open.
    function drinkOrder() as Array<Number> {
        return [DRINK_MUG, DRINK_BOTTLE, DRINK_DARK, DRINK_PILS, DRINK_WHEAT, DRINK_WHEAT_FREE,
            DRINK_STOUT, DRINK_COLA, DRINK_SPEZI, DRINK_HERBAL] as Array<Number>;
    }

    //! Soft drinks only fizz, and the alert names them as such.
    function isSoft(drink as Number) as Boolean {
        return drink >= DRINK_COLA && drink <= DRINK_HERBAL;
    }

    //! The stored calories, or the drink's preset if they are missing or out of range.
    function readCalories(drink as Number) as Float {
        var v = Application.Properties.getValue(KEY_CALORIES);
        if (v instanceof Number || v instanceof Float || v instanceof Long || v instanceof Double) {
            var f = (v as Numeric).toFloat();
            if (f >= MIN_CALORIES && f <= MAX_CALORIES) {
                return f;
            }
        }
        return DRINK_CALORIES[drink];
    }

    // Reads a list setting whose valid values are 0..count-1.
    function readNumber(key as String, fallback as Number, count as Number) as Number {
        var v = Application.Properties.getValue(key);
        if (v instanceof Number && v >= 0 && v < count) {
            return v;
        }
        return fallback;
    }

    function readBool(key as String, fallback as Boolean) as Boolean {
        var v = Application.Properties.getValue(key);
        return (v instanceof Boolean) ? v : fallback;
    }
}
