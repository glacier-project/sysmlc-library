library package IndustrialInterfaces {
    doc /* Protocol-independent access to machine nodes. Access says what the machine
         * offers on a node. Using a node in a service never grants an operation.
         * Channels, NodeIds and topics belong to the exposure configuration. */

    enum def Operation {
        read;
        write;
        observe;
        invoke;
    }

    metadata def Access {
        doc /* The operations a node offers: `@Access { allowed = (Operation::read); }`. */
        attribute allowed : Operation[1..*];
    }
}
