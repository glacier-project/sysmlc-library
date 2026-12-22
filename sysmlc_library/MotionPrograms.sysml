library package MotionPrograms {
    doc /* Motion programs of a cell: moves of its arms, one after the other.
         *
         * A MotionProgram is an action def whose steps are action usages typed by the
         * moves below. The first step comes first, each next one follows through a
         * succession (then). A tool runs them in that order, one at a time, each for its
         * duration. Every move names its arm through its cell, such as pair.left, and
         * all moves of a program belong to one cell.
         *
         * MoveJoints interpolates the joint values linearly from where the arm is to q.
         * MoveTo solves the inverse kinematics for its target from where the arm is, then
         * moves like MoveJoints. Grip opens or closes the arm's gripper. */

    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    public import SerialKinematics::*;
    public import SpatialQuantities::Frame;

    action def MotionProgram {
        doc /* The program of the cell its moves name. */
    }

    abstract action def Move {
        ref part arm : SerialArm;
        attribute duration : DurationValue;
    }

    action def MoveJoints :> Move {
        doc /* Joint values to reach, one per joint, base to flange, in rad or m. */
        attribute q : Real[1..*] ordered;
    }

    action def MoveTo :> Move {
        doc /* A pose to reach, in relativeTo, or in the world frame without it. task
             * says which part of it counts. */
        attribute target : Placement;
        ref part relativeTo : Frame[0..1];
        attribute task : TaskSpace default TaskSpace::positionToolAxis;
    }

    action def Grip :> Move {
        doc /* Close or open the arm's gripper. */
        attribute closed : Boolean;
    }
}
