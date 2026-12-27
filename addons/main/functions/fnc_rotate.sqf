/*
 * Rotates a vector around a unit axis (Rodrigues' formula).
 *
 * Arguments:
 * 0: Vector <ARRAY>
 * 1: Axis, unit length <ARRAY>
 * 2: Angle in degrees <NUMBER>
 *
 * Return Value:
 * Rotated vector <ARRAY>
 */
params ["_vector", "_axis", "_angle"];

(_vector vectorMultiply cos _angle)
    vectorAdd ((_axis vectorCrossProduct _vector) vectorMultiply sin _angle)
    vectorAdd (_axis vectorMultiply ((_axis vectorDotProduct _vector) * (1 - cos _angle)))
