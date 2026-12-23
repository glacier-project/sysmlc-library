library package IndustrialProcedures {
    doc /* The process side of a machine contract. Local extensions, not ISA-95 types.
         * A Recipe orders Tasks, a Task performs Services, and only a Service reads,
         * writes, calls or waits on machine nodes. A verifier derives each operation
         * from the service's actions, such as WRITE from an assignment. */

    abstract action def Recipe;
    abstract action def Task;
    abstract action def Service;
}
