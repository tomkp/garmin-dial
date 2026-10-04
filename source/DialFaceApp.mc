import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! An analog watch face: hands over three gauges, for heart rate, steps and
//! the battery, with the date and VO2 max round the dial.
class DialFaceApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new DialFaceView()];
    }
}
