library package IndustrialData {
    doc /* Value domains shared by industrial machine data. A domain is a feature with
         * an invariant on `that`. Subset it: `attribute level :> normalizedValue;`.
         * Keep each invariant a closed interval with constant bounds: a verifier that
         * cannot evaluate a predicate reports it as unverified. */
    private import ScalarValues::*;

    feature normalizedValue : Real[1] {
        doc /* A dimensionless ratio in [0, 1]. */
        inv inRange { that >= 0.0 and that <= 1.0 }
    }
}
