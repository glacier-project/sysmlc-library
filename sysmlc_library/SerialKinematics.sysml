library package SerialKinematics {
    doc /* Kinematics of serial arms by Denavit-Hartenberg parameters.
         *
         * A robot type is a SerialArm: its joints, base to flange, each one row of the DH
         * table. Where the arm stands (mounting) and where its tool centre point is on the
         * flange (tool) are kept apart, so one arm type serves any cell and any tool.
         *
         * A calc def specializing ForwardKinematics or InverseKinematics binds an arm, a
         * mounting and a tool. The model holds the parameters only. A tool computes the
         * kinematics from them. */

    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    public import SpatialQuantities::Placement;
    private import SpatialQuantities::*;

    enum def JointKind {
        doc /* What the joint variable moves. */
        enum revolute;   // the angle about z, added to theta
        enum prismatic;  // the offset along z, added to d
    }

    enum def DHConvention {
        enum distal;     // standard DH: A_i = Rz(theta_i) Tz(d_i) Tx(a_i) Rx(alpha_i)
        enum proximal;   // modified DH (Craig): A_i = Rx(alpha_i-1) Tx(a_i-1) Rz(theta_i) Tz(d_i)
    }

    enum def TaskSpace {
        doc /* What an inverse kinematics solution must reach. */
        enum position;          // the tool centre point position, 3 constraints
        enum positionToolAxis;  // the position and the tool's z axis, 5 constraints
        enum full;              // the position and the orientation, 6 constraints
    }

    attribute def Joint {
        doc /* One row of the DH table. lower and upper limit the joint variable, in rad for
             * a revolute joint and in m for a prismatic one. */
        attribute kind : JointKind default JointKind::revolute;
        attribute d : LengthValue default 0.0 [m];
        attribute a : LengthValue default 0.0 [m];
        attribute alpha : AngularMeasureValue default 0.0 [rad];
        attribute theta : AngularMeasureValue default 0.0 [rad];
        attribute lower : Real;
        attribute upper : Real;
        attribute link : Link[0..1];
        attribute drive : PositionDrive[0..1];
    }

    attribute def PositionDrive {
        doc /* A position servo on a revolute joint, for a tool that simulates the arm:
             * torque = stiffness (setpoint - q) - damping dq/dt. A joint without a drive is
             * passive: nothing moves it but the physics. */
        attribute stiffness : RotationalStiffnessValue;
        attribute damping : RotationalDampingValue;
    }

    attribute def Gripper {
        doc /* Two fingers on the tool, sliding symmetrically along its x axis towards the
             * tool centre point. opening is their distance when open, zero when closed. Each
             * finger is a box of fingerLength along the tool z axis, a tenth of that across,
             * of fingerMass. Each finger has a position servo, one command drives both. */
        attribute opening : LengthValue;
        attribute fingerLength : LengthValue;
        attribute fingerMass : MassValue;
        attribute stiffness : TranslationalStiffnessValue;
        attribute damping : TranslationalDampingValue;
    }

    attribute def Link {
        doc /* The body the joint moves, for a tool that builds a physical model of the arm.
             * It is a capsule of uniform density from the joint's origin to the next joint's
             * origin, or to the flange for the last joint. Its inertia follows from the
             * shape. A sphere stands in when the two origins coincide. This is a
             * simplification: a real link has its own geometry and inertia. */
        attribute mass : MassValue;
        attribute radius : LengthValue;
    }

    abstract part def Arm {
        doc /* An arm a cell places and moves. A SerialArm gives its kinematics as a DH table.
             * A tool may give it otherwise, such as from an imported simulation model. */
    }

    part def SerialArm :> Arm {
        doc /* A serial arm: its joints, base to flange, in declaration order. */
        attribute convention : DHConvention default DHConvention::distal;
        attribute joints : Joint[1..*] ordered;
        attribute gripper : Gripper[0..1];
    }

    abstract calc def ArmKinematics {
        doc /* The arm, its base in the world frame (mounting) and its tool centre point in
             * the flange frame (tool). */
        ref part arm : Arm;
        attribute mounting : Placement;
        attribute tool : Placement;
    }

    calc def ForwardKinematics :> ArmKinematics {
        doc /* The tool centre point in the world frame for the joint values q, one per
             * joint, base to flange. */
        in q : Real[1..*] ordered;
        return tcp : Placement;
    }

    calc def InverseKinematics :> ArmKinematics {
        doc /* Joint values that bring the tool centre point to target, in the world frame.
             * Among several solutions the one nearest to seed, the current joint values,
             * wins. task says which components of target must be reached. */
        attribute task : TaskSpace default TaskSpace::positionToolAxis;
        in target : Placement;
        in seed : Real[1..*] ordered;
        return q : Real[1..*] ordered;
    }
}
