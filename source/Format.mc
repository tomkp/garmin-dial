import Toybox.Lang;

//! The face's words and numbers. The day and month are in English capitals,
//! as on Dot Face and Mono Face.
module Format {
    const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"] as Array<String>;
    const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"] as Array<String>;

    //! "SAT 3 OCT", from Gregorian's short format: the day of the week from
    //! 1 (Sunday), the month from 1.
    function date(dayOfWeek as Number, day as Number, month as Number) as String {
        return DAYS[dayOfWeek - 1] + " " + day + " " + MONTHS[month - 1];
    }

    //! "62", or "--" when there's nothing to show.
    function reading(value as Number?) as String {
        return value != null ? value.toString() : "--";
    }

    //! How hard the heart is working: how far `heartRate` is from resting to
    //! maximum (the heart rate reserve), from 0 to 1.
    function reserve(heartRate as Number, resting as Number, maximum as Number) as Float {
        if (maximum <= resting) {
            return 0.0;
        }
        var fraction = (heartRate - resting).toFloat() / (maximum - resting);
        return fraction < 0.0 ? 0.0 : fraction > 1.0 ? 1.0 : fraction;
    }

    //! How far `value` is toward `goal`, from 0 to 1: nothing without a goal,
    //! and all of it only once it's reached.
    function progress(value as Number, goal as Number?) as Float {
        if (goal == null || goal <= 0) {
            return 0.0;
        }
        return value >= goal ? 1.0 : value.toFloat() / goal;
    }
}
