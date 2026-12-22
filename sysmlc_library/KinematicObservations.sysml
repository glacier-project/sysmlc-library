library package KinematicObservations {
    doc /* Agreement between the tool centre point a model predicts and the one observed,
         * in a simulator or on a robot, configuration by configuration.
         *
         * A KinematicAgreement binds an arm of a cell, says which part of the pose is
         * compared (task) and how far apart the two may be. A tool records one sample per
         * configuration: the distance between the two points, the angle between the two
         * tool z axes and the angle of the relative rotation, all in [0, pi] for angles.
         * The requirement holds for a sample when the compared parts are within the
         * tolerances, and for an observation when it holds for every sample.
         *
         * Derived from the KerML pilot (datatypes Observation, PointComparison,
         * DirectedAxisComparison, PoseComparison). */

    private import ISQ::*;
    private import SI::*;
    public import SerialKinematics::*;

    requirement def KinematicAgreement {
        doc /* position compares the points, positionToolAxis also the tool z axes with
             * their direction, full also the whole orientation. */
        subject arm : SerialArm;
        attribute task : TaskSpace default TaskSpace::full;
        attribute positionTolerance : LengthValue;
        attribute angleTolerance : AngularMeasureValue;

        // One sample, as a tool measures it.
        attribute distance : LengthValue;
        attribute axisAngle : AngularMeasureValue;
        attribute rotationAngle : AngularMeasureValue;

        assume constraint positiveTolerances {
            positionTolerance > 0.0 [m] and angleTolerance > 0.0 [rad]
        }
        require constraint samePoint {
            distance >= 0.0 [m] and distance <= positionTolerance
        }
        require constraint sameDirection {
            task == TaskSpace::position or
            (axisAngle >= 0.0 [rad] and axisAngle <= angleTolerance)
        }
        require constraint sameOrientation {
            task != TaskSpace::full or
            (rotationAngle >= 0.0 [rad] and rotationAngle <= angleTolerance)
        }
    }

    requirement def TcpClearance {
        doc /* Two arms of a cell keep their tool centre points apart. A tool records, per
             * sample of the whole cell, the distance between the two observed points. */
        subject one : SerialArm;
        ref part other : SerialArm;
        attribute minimumDistance : LengthValue;
        // One sample, as a tool measures it.
        attribute distance : LengthValue;

        assume constraint positiveDistance { minimumDistance > 0.0 [m] }
        require constraint apart { distance >= minimumDistance }
    }
}
