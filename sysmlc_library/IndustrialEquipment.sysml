library package IndustrialEquipment {
    doc /* Equipment roles of discrete production after ISA-95 (IEC 62264-1). A local
         * subset: only the roles sysmlc-mdm models use. These are roles of the
         * role-based equipment hierarchy, not levels of the functional hierarchy.
         * ProductionEquipment is a local extension: the machine whose data model is
         * exposed. Conformance to ISA-95 is not claimed. */

    abstract part def WorkCenter;
    abstract part def WorkUnit;
    abstract part def ProductionEquipment;

    part def ProductionLine :> WorkCenter {
        part workCells : WorkCell[1..*];
    }

    part def WorkCell :> WorkUnit {
        part equipment : ProductionEquipment[1..*];
    }
}
