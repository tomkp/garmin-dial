import Toybox.Lang;

//! Made-up readings for the simulator, which has walked no steps and has no
//! VO2 max: `scripts/sim.sh demo` builds them in, for screenshots. Three
//! quarters of the way to the step goal, on a resting heart rate.
(:demo)
module Readings {
    function heartRate() as Number? {
        return 54;
    }

    function restingHeartRate() as Number? {
        return 46;
    }

    function maxHeartRate() as Number {
        return 186;
    }

    function vo2Max() as Number? {
        return 52;
    }

    function steps() as Number {
        return 7614;
    }

    function stepGoal() as Number? {
        return 10000;
    }

    function battery() as Number {
        return 76;
    }

    function charging() as Boolean {
        return false;
    }
}
