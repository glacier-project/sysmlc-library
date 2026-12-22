library package SpatialQuantities {
    doc /* Positions, directions, orientations and placements of rigid bodies, and the
         * rotational quantities ISQ does not define. Lengths are in metres, angles in
         * radians. A rotation by roll, pitch and yaw is Rz(yaw) Ry(pitch) Rx(roll), as in
         * URDF. A quaternion is (w, x, y, z). */

    private import ScalarValues::*;
    private import Quantities::*;
    private import MeasurementReferences::*;
    private import ISQBase::*;
    private import ISQ::*;
    private import SI::*;

    // Rotational quantities

    attribute def RotationalStiffnessUnit :> DerivedUnit {
        doc /* N*m/rad: torque per angle. The angle has dimension one, so L^2*M*T^-2. */
        private attribute lengthPF : QuantityPowerFactor[1] { :>> quantity = isq.L; :>> exponent = 2; }
        private attribute massPF : QuantityPowerFactor[1] { :>> quantity = isq.M; :>> exponent = 1; }
        private attribute durationPF : QuantityPowerFactor[1] { :>> quantity = isq.T; :>> exponent = -2; }
        attribute :>> quantityDimension { :>> quantityPowerFactors = (lengthPF, massPF, durationPF); }
    }

    attribute def RotationalStiffnessValue :> ScalarQuantityValue {
        doc /* Torque per radian, such as a joint spring or a servo's position gain. */
        attribute :>> num : Real;
        attribute :>> mRef : RotationalStiffnessUnit[1];
    }

    attribute def RotationalDampingUnit :> DerivedUnit {
        doc /* N*m*s/rad: torque per angular velocity, L^2*M*T^-1. */
        private attribute lengthPF : QuantityPowerFactor[1] { :>> quantity = isq.L; :>> exponent = 2; }
        private attribute massPF : QuantityPowerFactor[1] { :>> quantity = isq.M; :>> exponent = 1; }
        private attribute durationPF : QuantityPowerFactor[1] { :>> quantity = isq.T; :>> exponent = -1; }
        attribute :>> quantityDimension { :>> quantityPowerFactors = (lengthPF, massPF, durationPF); }
    }

    attribute def RotationalDampingValue :> ScalarQuantityValue {
        doc /* Torque per radian per second, such as viscous joint damping or a servo's
             * velocity gain. */
        attribute :>> num : Real;
        attribute :>> mRef : RotationalDampingUnit[1];
    }

    // Translational stiffness and damping, of a spring along a line

    attribute def TranslationalStiffnessUnit :> DerivedUnit {
        private attribute massPF : QuantityPowerFactor[1] { :>> quantity = isq.M; :>> exponent = 1; }
        private attribute durationPF : QuantityPowerFactor[1] { :>> quantity = isq.T; :>> exponent = -2; }
        attribute :>> quantityDimension { :>> quantityPowerFactors = (massPF, durationPF); }
    }

    attribute def TranslationalStiffnessValue :> ScalarQuantityValue {
        attribute :>> num : Real;
        attribute :>> mRef : TranslationalStiffnessUnit[1];
    }

    attribute def TranslationalDampingUnit :> DerivedUnit {
        private attribute massPF : QuantityPowerFactor[1] { :>> quantity = isq.M; :>> exponent = 1; }
        private attribute durationPF : QuantityPowerFactor[1] { :>> quantity = isq.T; :>> exponent = -1; }
        attribute :>> quantityDimension { :>> quantityPowerFactors = (massPF, durationPF); }
    }

    attribute def TranslationalDampingValue :> ScalarQuantityValue {
        attribute :>> num : Real;
        attribute :>> mRef : TranslationalDampingUnit[1];
    }

    // Spatial values

    attribute def Vector3 {
        doc /* A point or an offset. */
        attribute x : LengthValue default 0.0 [m];
        attribute y : LengthValue default 0.0 [m];
        attribute z : LengthValue default 0.0 [m];
    }

    attribute def Direction {
        doc /* A direction without unit, such as a joint axis. */
        attribute x : Real;
        attribute y : Real;
        attribute z : Real;
    }

    attribute def Quaternion {
        doc /* An orientation, (w, x, y, z). The default is the identity. */
        attribute w : Real default 1.0;
        attribute x : Real default 0.0;
        attribute y : Real default 0.0;
        attribute z : Real default 0.0;
    }

    attribute def AngleRange {
        doc /* The limits of an angle. */
        attribute lower : AngularMeasureValue;
        attribute upper : AngularMeasureValue;
    }

    attribute def Placement {
        doc /* A rigid placement: the translation (x, y, z), then the rotation
             * Rz(yaw) Ry(pitch) Rx(roll). The default is the identity. */
        attribute x : LengthValue default 0.0 [m];
        attribute y : LengthValue default 0.0 [m];
        attribute z : LengthValue default 0.0 [m];
        attribute roll : AngularMeasureValue default 0.0 [rad];
        attribute pitch : AngularMeasureValue default 0.0 [rad];
        attribute yaw : AngularMeasureValue default 0.0 [rad];
    }

    part def Frame {
        doc /* A named frame of a cell: its placement in its parent frame, or in the world
             * frame when it has no parent. Frames compose along their parents. */
        ref part parent : Frame[0..1];
        attribute placement : Placement;
    }
}
