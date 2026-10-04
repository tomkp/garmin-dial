import Toybox.Lang;
import Toybox.Test;

(:test)
function dateIsTheDayTheDateAndTheMonth(logger as Logger) as Boolean {
    Test.assertEqual(Format.date(7, 3, 10), "SAT 3 OCT");
    Test.assertEqual(Format.date(1, 28, 12), "SUN 28 DEC");
    Test.assertEqual(Format.date(2, 1, 1), "MON 1 JAN");
    return true;
}

(:test)
function reserveRunsFromRestingToMaximum(logger as Logger) as Boolean {
    Test.assertEqual(Format.reserve(46, 46, 186), 0.0);
    Test.assertEqual(Format.reserve(116, 46, 186), 0.5);
    Test.assertEqual(Format.reserve(186, 46, 186), 1.0);
    return true;
}

(:test)
function reserveStaysBetweenNothingAndAll(logger as Logger) as Boolean {
    Test.assertEqual(Format.reserve(40, 46, 186), 0.0);
    Test.assertEqual(Format.reserve(200, 46, 186), 1.0);
    Test.assertEqual(Format.reserve(60, 186, 186), 0.0);
    return true;
}

(:test)
function aMissingReadingIsDashes(logger as Logger) as Boolean {
    Test.assertEqual(Format.reading(54), "54");
    Test.assertEqual(Format.reading(null), "--");
    return true;
}

(:test)
function progressRunsTowardTheGoal(logger as Logger) as Boolean {
    Test.assertEqual(Format.progress(0, 10000), 0.0);
    Test.assertEqual(Format.progress(7500, 10000), 0.75);
    Test.assertEqual(Format.progress(10000, 10000), 1.0);
    Test.assertEqual(Format.progress(25000, 10000), 1.0);
    return true;
}

(:test)
function noProgressWithoutAGoal(logger as Logger) as Boolean {
    Test.assertEqual(Format.progress(5000, null), 0.0);
    Test.assertEqual(Format.progress(5000, 0), 0.0);
    return true;
}
