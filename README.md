# sysmlc-library

SysML v2 and KerML libraries for sysmlc. Installing sysmlc installs this
package, and sysmlc loads every library in it automatically through the
`sysmlc.libraries` entry point. The files also work from any editor: see
Editor setup. The package has no dependency on sysmlc.

## Libraries

### FixedWidthScalarValues

Fixed-width numeric features (`int8` ... `uint64`, `float32`, `float64`)
whose ranges follow C's `<stdint.h>`. The library defines attribute usages to
subset, not datatypes:

```sysml
private import FixedWidthScalarValues::*;
attribute count :> uint8 := 0;
```

Plain literals and arithmetic type-check without casts. Each feature carries
its range as an invariant, which subsetting attributes inherit.

Widths go on attributes, not on a quantity's `num` (sysmlc ignores it there).

### SpatialQuantities

Positions, directions, orientations and placements of rigid bodies, in
metres and radians: `Vector3`, `Direction`, `Quaternion` (w, x, y, z),
`AngleRange` and `Placement`. A placement translates by (x, y, z), then
rotates by Rz(yaw) Ry(pitch) Rx(roll), as URDF does. It also defines the
rotational stiffness (N·m/rad) and damping (N·m·s/rad), and the
translational stiffness (N/m) and damping (N·s/m), that ISQ lacks. A
`Frame` is a placement relative to its optional `parent` frame, so a
target can be given on a table or a fixture.

### SerialKinematics

An `Arm` is what a cell places and moves. Every def that names an arm
(`ForwardKinematics`, the requirements, the moves) takes an `Arm`. A tool
may define arms of its own, such as an imported simulation model.

Serial arms by Denavit-Hartenberg parameters. A `SerialArm` is an `Arm` and lists its
joints, base to flange, each one row of the DH table. A calc def that
specializes `ForwardKinematics` or `InverseKinematics` binds an arm, its
mounting and its tool:

```sysml
private import SerialKinematics::*;
private import SI::*;
part def TwoLink :> SerialArm {
    attribute :>> joints = (
        new Joint(a = 0.3 [m], lower = -3.0, upper = 3.0),
        new Joint(a = 0.2 [m], lower = -3.0, upper = 3.0)
    );
}
part robot : TwoLink;
calc def Fk :> ForwardKinematics { ref part :>> arm = robot; }
```

`ForwardKinematics` takes the joint values `q` and returns the tool
centre point as a `Placement`. `InverseKinematics` takes a `target`
placement and the current joint values `seed`, and returns the joint
values nearest to `seed`. Its `task` says which components of the target
count.

A joint may carry the `Link` it moves: a mass and a radius. A tool that
builds a physical model draws it as a capsule of uniform density from the
joint to the next one, so the DH lengths shape both the kinematics and the
bodies:

```sysml
new Joint(a = 0.3 [m], lower = -3.0, upper = 3.0,
          link = new Link(mass = 1.0 [kg], radius = 0.03 [m]))
```

A revolute joint may carry a `PositionDrive`, a position servo with its
stiffness and damping. A joint without one is passive. An arm may carry a
`Gripper`: two fingers on the tool that slide along its x axis, with
their opening, length, mass, stiffness and damping:

```sysml
new Joint(a = 0.3 [m], lower = -3.0, upper = 3.0,
          drive = new PositionDrive(stiffness = 50 [N*m/rad],
                                    damping = 5 [N*m*s/rad]))
```

### KinematicObservations

A `KinematicAgreement` is a requirement on an arm of a cell: the tool
centre point a model predicts and the one observed, in a simulator or on
a robot, agree within tolerances. `task` says what is compared:
`position` the points, `positionToolAxis` also the tool z axes with their
direction, `full` also the whole orientation. A tool records one sample
per configuration (`distance`, `axisAngle`, `rotationAngle`) and judges it
on the require constraints `samePoint`, `sameDirection` and
`sameOrientation`. The assume constraint `positiveTolerances` asks for
positive tolerances:

```sysml
private import KinematicObservations::*;
requirement tcpAgrees : KinematicAgreement {
    subject :>> arm = robot;
    attribute :>> task = TaskSpace::positionToolAxis;
    attribute :>> positionTolerance = 1 [mm];
    attribute :>> angleTolerance = 1 [degree];
}
```

A `TcpClearance` asks that the tool centre points of two arms stay at
least `minimumDistance` apart. Its verdict belongs to both arms:

```sysml
requirement apart : TcpClearance {
    subject :>> one = cell.left;
    ref part :>> other = cell.right;
    attribute :>> minimumDistance = 0.2 [m];
}
```

### MotionPrograms

A `MotionProgram` is an action def whose steps are moves of the arms of
one cell, ordered by successions. `MoveJoints` interpolates to joint
values, `MoveTo` reaches a placement, given in the world or relative to a
`Frame`, and `Grip` opens or closes a gripper. Every move takes a
`duration`:

```sysml
private import MotionPrograms::*;
action def pick :> MotionProgram {
    action home : MoveJoints {
        ref part :>> arm = cell.left;
        attribute :>> q = (0.0, 0.0);
        attribute :>> duration = 1 [s];
    }
    then action reach : MoveTo {
        ref part :>> arm = cell.left;
        attribute :>> target = new Placement(x = 0.3 [m], y = 0.2 [m]);
        attribute :>> duration = 2 [s];
    }
}
```

## Editor setup

Point Syside at a library file in `syside.toml` with a `./`-prefixed relative
path (`../lib` does not work):

```toml
include = ["./path/to/sysmlc_library/FixedWidthScalarValues.kerml"]
```

## Versioning

Semantic versions. Library elements are only ever added, never renamed or
removed.
