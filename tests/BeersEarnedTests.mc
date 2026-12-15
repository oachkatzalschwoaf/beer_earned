import Toybox.Activity;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

// Unit tests (Run No Evil). They only exist in builds made with --unit-test and run
// inside the simulator: see "Tests" in CLAUDE.md. Every (:test) function is a test;
// shared helpers live in the (:test) class TestKit.

(:test)
function testDisplayValueRounding(logger as Logger) as Boolean {
    var ok = TestKit.expect(logger, BeerMath.displayValue(2.7f, BeerSettings.ROUND_DOWN), 2.0f, "down");
    ok = TestKit.expect(logger, BeerMath.displayValue(2.7f, BeerSettings.ROUND_NEAREST), 3.0f, "nearest") && ok;
    ok = TestKit.expect(logger, BeerMath.displayValue(2.2f, BeerSettings.ROUND_NEAREST), 2.0f, "nearest low") && ok;
    ok = TestKit.expect(logger, BeerMath.displayValue(2.2f, BeerSettings.ROUND_UP), 3.0f, "up") && ok;
    ok = TestKit.expect(logger, BeerMath.displayValue(2.0f, BeerSettings.ROUND_UP), 2.0f, "up exact") && ok;
    ok = TestKit.expect(logger, BeerMath.displayValue(2.79f, BeerSettings.ROUND_EXACT), 2.7f, "exact truncates") && ok;
    // 405 kcal / 150 is 2.7 within float error and must not show as 2.6.
    ok = TestKit.expect(logger, BeerMath.displayValue(405.0f / 150.0f, BeerSettings.ROUND_EXACT), 2.7f, "exact float error") && ok;
    return ok;
}

(:test)
function testCountText(logger as Logger) as Boolean {
    var ok = TestKit.expect(logger, BeerMath.countText(3.0f, BeerSettings.ROUND_DOWN), "3", "whole");
    ok = TestKit.expect(logger, BeerMath.countText(0.4f, BeerSettings.ROUND_DOWN), "0", "zero") && ok;
    ok = TestKit.expect(logger, BeerMath.countText(12.96f, BeerSettings.ROUND_EXACT), "12.9", "one decimal") && ok;
    ok = TestKit.expect(logger, BeerMath.countText(2.0f, BeerSettings.ROUND_EXACT), "2.0", "decimal of whole") && ok;
    return ok;
}

(:test)
function testFillFraction(logger as Logger) as Boolean {
    var ok = TestKit.expect(logger, BeerMath.fillFraction(2.25f), 0.25f, "quarter");
    ok = TestKit.expect(logger, BeerMath.fillFraction(3.0f), 0.0f, "empty on a whole beer") && ok;
    ok = TestKit.expect(logger, BeerMath.fillFraction(0.0f), 0.0f, "start") && ok;
    return ok;
}

(:test)
function testDrinkName(logger as Logger) as Boolean {
    var ok = TestKit.expect(logger, BeerMath.drinkName("Beer (bottle)"), "Beer", "vessel cut");
    return TestKit.expect(logger, BeerMath.drinkName("Alcohol-free wheat"), "Alcohol-free wheat", "plain") && ok;
}

(:test)
function testFitText(logger as Logger) as Boolean {
    var ok = TestKit.expect(logger, BeerMath.fitText("Spezi", 23), "Spezi", "short");
    ok = TestKit.expect(logger, BeerMath.fitText("abcdef", 4), "abcd", "cut") && ok;
    // "ä" takes two bytes of UTF-8: it fits whole or not at all.
    ok = TestKit.expect(logger, BeerMath.fitText("aää", 4), "aä", "no half character") && ok;
    return TestKit.expect(logger, BeerMath.fitText("aää", 5), "aää", "exactly full") && ok;
}

(:test)
function testDrinkTables(logger as Logger) as Boolean {
    var n = BeerSettings.DRINK_COUNT;
    var ok = TestKit.expect(logger, BeerSettings.DRINK_SHAPES.size(), n, "shapes");
    ok = TestKit.expect(logger, BeerSettings.DRINK_CALORIES.size(), n, "calories") && ok;
    ok = TestKit.expect(logger, BeerRenderer.BEER_COLORS.size(), n, "colours") && ok;
    ok = TestKit.expect(logger, BeerRenderer.HIGHLIGHT_COLORS.size(), n, "highlights") && ok;
    ok = TestKit.expect(logger, (choiceLabels(BeerSettings.KEY_DRINK) as Array).size(), n, "labels") && ok;
    // The display order lists every drink once.
    var order = BeerSettings.drinkOrder();
    ok = TestKit.expect(logger, order.size(), n, "order") && ok;
    for (var i = 0; i < n; i++) {
        ok = TestKit.expect(logger, order.indexOf(i) >= 0, true, "drink " + i + " listed") && ok;
    }
    return ok;
}

(:test)
function testPhoneLabelsNamePresets(logger as Logger) as Boolean {
    // The phone's drink list, indexed by DRINK_* like choiceLabels(). Its labels are
    // fixed strings, so they must follow DRINK_CALORIES by hand.
    var phone = [Rez.Strings.DrinkMugKcal, Rez.Strings.DrinkPilsKcal, Rez.Strings.DrinkWheatKcal,
        Rez.Strings.DrinkBottleKcal, Rez.Strings.DrinkStoutKcal, Rez.Strings.DrinkColaKcal,
        Rez.Strings.DrinkSpeziKcal, Rez.Strings.DrinkHerbalKcal,
        Rez.Strings.DrinkWheatFreeKcal, Rez.Strings.DrinkDarkKcal] as Array<ResourceId>;
    var labels = choiceLabels(BeerSettings.KEY_DRINK) as Array<ResourceId>;
    var ok = TestKit.expect(logger, phone.size(), BeerSettings.DRINK_COUNT, "count");
    for (var i = 0; i < phone.size(); i++) {
        var want = (WatchUi.loadResource(labels[i]) as String) + " – "
            + caloriesText(BeerSettings.DRINK_CALORIES[i]);
        ok = TestKit.expect(logger, WatchUi.loadResource(phone[i]), want, "drink " + i) && ok;
    }
    return ok;
}

(:test)
function testPresetFollowsTheDrink(logger as Logger) as Boolean {
    TestKit.defaults();
    TestKit.set(BeerSettings.KEY_CALORIES, 180.0f); // stored, but not ticked
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_COLA);
    var cola = new BeerSettings.Config().caloriesPerBeer;
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_WHEAT_FREE);
    var wheatFree = new BeerSettings.Config().caloriesPerBeer;
    TestKit.defaults();
    var ok = TestKit.expect(logger, cola, 139.0f, "cola");
    return TestKit.expect(logger, wheatFree, 160.0f, "alcohol-free wheat") && ok;
}

(:test)
function testOwnCaloriesCountForEveryDrink(logger as Logger) as Boolean {
    TestKit.defaults();
    TestKit.set(BeerSettings.KEY_CUSTOM_CALORIES, true);
    TestKit.set(BeerSettings.KEY_CALORIES, 180.0f);
    var mug = new BeerSettings.Config().caloriesPerBeer;
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_COLA);
    var cola = new BeerSettings.Config().caloriesPerBeer;
    TestKit.defaults();
    var ok = TestKit.expect(logger, mug, 180.0f, "mug");
    return TestKit.expect(logger, cola, 180.0f, "kept for cola") && ok;
}

(:test)
function testInvalidSettingsFallBack(logger as Logger) as Boolean {
    TestKit.defaults();
    TestKit.set(BeerSettings.KEY_DRINK, 99);
    TestKit.set(BeerSettings.KEY_CUSTOM_CALORIES, true);
    TestKit.set(BeerSettings.KEY_CALORIES, 0.0f);
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.drink, BeerSettings.DRINK_MUG, "drink");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 210.0f, "calories") && ok;
}

(:test)
function testTallySetting(logger as Logger) as Boolean {
    TestKit.defaults();
    var ok = TestKit.expect(logger, new BeerSettings.Config().tally, true, "default on");
    TestKit.set(BeerSettings.KEY_TALLY, false);
    ok = TestKit.expect(logger, new BeerSettings.Config().tally, false, "off") && ok;
    TestKit.set(BeerSettings.KEY_TALLY, 5);
    ok = TestKit.expect(logger, new BeerSettings.Config().tally, true, "invalid") && ok;
    TestKit.defaults();
    return ok;
}

(:test)
function testRecordedName(logger as Logger) as Boolean {
    TestKit.defaults();
    var view = new RecordingView();
    var mug = view.drinkName();
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_BOTTLE);
    view.reloadSettings();
    var bottle = view.drinkName();
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_SPEZI);
    TestKit.set(BeerSettings.KEY_CUSTOM_NAME, true); // ticked, but no name yet
    view.reloadSettings();
    var unnamed = view.drinkName();
    TestKit.set(BeerSettings.KEY_NAME, "Feierabendbier");
    view.reloadSettings();
    var own = view.drinkName();
    TestKit.set(BeerSettings.KEY_NAME, "Wöchentliches Feierabendbier"); // 29 bytes
    view.reloadSettings();
    var cut = view.drinkName();
    TestKit.set(BeerSettings.KEY_CUSTOM_NAME, false);
    view.reloadSettings();
    var unticked = view.drinkName();
    TestKit.defaults();
    // The simulator runs the tests in English.
    var ok = TestKit.expect(logger, mug, "Beer", "mug");
    ok = TestKit.expect(logger, bottle, "Beer", "bottle") && ok;
    ok = TestKit.expect(logger, unnamed, "Spezi", "no own name yet") && ok;
    ok = TestKit.expect(logger, own, "Feierabendbier", "own name") && ok;
    ok = TestKit.expect(logger, cut, "Wöchentliches Feierabe", "cut to 23 bytes") && ok;
    return TestKit.expect(logger, unticked, "Spezi", "unticked") && ok;
}

(:test)
function testUpdateKeepsOwnCalories(logger as Logger) as Boolean {
    TestKit.update(BeerSettings.DRINK_WHEAT, 180.0f);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.customCalories, true, "ticked");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 180.0f, "kept") && ok;
}

(:test)
function testUpdateReplacesOldPresets(logger as Logger) as Boolean {
    // The wheat beer preset of 1.4.0 and the bottle preset of 1.2.0.
    TestKit.update(BeerSettings.DRINK_WHEAT, 142.0f);
    BeerSettings.migrate();
    var wheat = new BeerSettings.Config();
    TestKit.update(BeerSettings.DRINK_BOTTLE, 140.0f);
    BeerSettings.migrate();
    var bottle = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, wheat.customCalories, false, "not ticked");
    ok = TestKit.expect(logger, wheat.caloriesPerBeer, 215.0f, "new wheat beer preset") && ok;
    return TestKit.expect(logger, bottle.caloriesPerBeer, 210.0f, "new bottle preset") && ok;
}

(:test)
function testUpdateAfterDrinkChangeOnPhone(logger as Logger) as Boolean {
    // Cola chosen on the phone after the last run of 1.4.0, which saw wheat beer.
    TestKit.update(BeerSettings.DRINK_WHEAT, 142.0f);
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_COLA);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.customCalories, false, "not ticked");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 139.0f, "cola preset") && ok;
}

(:test)
function testUpgradeFromOldSettings(logger as Logger) as Boolean {
    TestKit.firstRun();
    TestKit.set(BeerSettings.KEY_OLD_STYLE, 4);
    TestKit.set(BeerSettings.KEY_OLD_SHAPE, BeerSettings.SHAPE_PINT);
    TestKit.set(BeerSettings.KEY_CALORIES, 180.0f);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.drink, BeerSettings.DRINK_STOUT, "stout");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 180.0f, "calories kept") && ok;
}

(:test)
function testUpgradeWithOldDefault(logger as Logger) as Boolean {
    // 150 kcal, the default before 1.2.0, and a pint of Pils.
    TestKit.firstRun();
    TestKit.set(BeerSettings.KEY_OLD_STYLE, 0);
    TestKit.set(BeerSettings.KEY_OLD_SHAPE, BeerSettings.SHAPE_PINT);
    TestKit.set(BeerSettings.KEY_CALORIES, 150.0f);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.drink, BeerSettings.DRINK_PILS, "pils");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 140.0f, "pils preset") && ok;
}

(:test)
function testDrinkChosenBeforeFirstRun(logger as Logger) as Boolean {
    TestKit.firstRun();
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_COLA);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    var ok = TestKit.expect(logger, cfg.drink, BeerSettings.DRINK_COLA, "choice kept");
    return TestKit.expect(logger, cfg.caloriesPerBeer, 139.0f, "cola preset") && ok;
}

(:test)
function testMigratesOnlyOnce(logger as Logger) as Boolean {
    TestKit.defaults();
    TestKit.set(BeerSettings.KEY_CALORIES, 180.0f);
    BeerSettings.migrate();
    var cfg = new BeerSettings.Config();
    TestKit.defaults();
    return TestKit.expect(logger, cfg.customCalories, false, "not ticked by a second run");
}

(:test)
function testMilestonesFollowTheDrink(logger as Logger) as Boolean {
    TestKit.defaults();
    TestKit.set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_COLA);
    var view = new RecordingView();
    TestKit.feed(view, [0, 138, 139, 278] as Array<Number>);
    TestKit.defaults();
    return TestKit.expect(logger, view.celebrated.toString(), "[1, 2]", "one alert per cola");
}

(:test)
function testMilestoneAlerts(logger as Logger) as Boolean {
    TestKit.defaults();
    var view = new RecordingView();
    TestKit.feed(view, [0, 100, 209, 210, 211, 419, 420, 640] as Array<Number>);
    return TestKit.expect(logger, view.celebrated.toString(), "[1, 2, 3]", "one alert per whole beer");
}

(:test)
function testNoAlertWhenAddedMidActivity(logger as Logger) as Boolean {
    TestKit.defaults();
    var view = new RecordingView();
    TestKit.feed(view, [440, 450, 630] as Array<Number>);
    return TestKit.expect(logger, view.celebrated.toString(), "[3]", "baseline from the first sample");
}

(:test)
function testNoAlertWhenSettingsJump(logger as Logger) as Boolean {
    TestKit.defaults();
    var view = new RecordingView();
    TestKit.feed(view, [0, 100] as Array<Number>);
    TestKit.set(BeerSettings.KEY_CUSTOM_CALORIES, true);
    TestKit.set(BeerSettings.KEY_CALORIES, 20.0f);
    view.reloadSettings();
    TestKit.feed(view, [110, 160] as Array<Number>);
    TestKit.defaults();
    // 0.5 -> 5.5 by the setting: no alert; 5.5 -> 8.0 by burning calories: alert.
    return TestKit.expect(logger, view.celebrated.toString(), "[8]", "new calories re-baseline");
}

(:test)
function testTimerResetStartsOver(logger as Logger) as Boolean {
    TestKit.defaults();
    var view = new RecordingView();
    TestKit.feed(view, [0, 440] as Array<Number>);
    view.onTimerReset();
    TestKit.feed(view, [0, 220] as Array<Number>);
    return TestKit.expect(logger, view.celebrated.toString(), "[2, 1]", "second activity counts from zero");
}

//! The data field with its celebrations recorded instead of shown, and no FIT
//! fields (creating them needs a running activity).
(:test)
class RecordingView extends BeersEarnedView {
    var celebrated as Array<Number> = [] as Array<Number>;

    function initialize() {
        BeersEarnedView.initialize();
    }

    protected function _createFitFields() as Void {
    }

    protected function _celebrate(count as Number) as Void {
        celebrated.add(count);
    }

    function drinkName() as String {
        return _drinkName;
    }
}

(:test)
class TestKit {

    static function feed(view as BeersEarnedView, calories as Array<Number>) as Void {
        var info = new Activity.Info();
        for (var i = 0; i < calories.size(); i++) {
            info.calories = calories[i];
            view.compute(info);
        }
    }

    static function set(key as String, value as Number or Float or Boolean or String) as Void {
        Application.Properties.setValue(key, value);
    }

    // The shipped defaults, already moved to the current settings layout.
    static function defaults() as Void {
        set(BeerSettings.KEY_DRINK, BeerSettings.DRINK_MUG);
        set(BeerSettings.KEY_CUSTOM_CALORIES, false);
        set(BeerSettings.KEY_CALORIES, 210.0f);
        set(BeerSettings.KEY_CUSTOM_NAME, false);
        set(BeerSettings.KEY_NAME, "");
        set(BeerSettings.KEY_TALLY, true);
        set(BeerSettings.KEY_OLD_STYLE, 2);
        set(BeerSettings.KEY_OLD_SHAPE, BeerSettings.SHAPE_MUG);
        Application.Storage.setValue(BeerSettings.STORED_LAYOUT, BeerSettings.LAYOUT);
        Application.Storage.deleteValue(BeerSettings.SEEN_DRINK);
        Application.Storage.deleteValue(BeerSettings.SEEN_CALORIES);
    }

    // As right after installing, or after updating from 1.1.0 or older: nothing stored.
    static function firstRun() as Void {
        defaults();
        Application.Storage.deleteValue(BeerSettings.STORED_LAYOUT);
    }

    // As right after updating from 1.2.0 to 1.4.0, whose last run saw this drink and
    // these calories.
    static function update(drink as Number, calories as Float) as Void {
        firstRun();
        set(BeerSettings.KEY_DRINK, drink);
        set(BeerSettings.KEY_CALORIES, calories);
        Application.Storage.setValue(BeerSettings.SEEN_DRINK, drink);
        Application.Storage.setValue(BeerSettings.SEEN_CALORIES, calories);
    }

    static function expect(logger as Logger, actual as Object?, expected as Object?, what as String) as Boolean {
        var ok = (actual == null) ? expected == null : actual.equals(expected);
        if (!ok) {
            logger.error(what + ": expected " + expected + ", got " + actual);
        }
        return ok;
    }
}
