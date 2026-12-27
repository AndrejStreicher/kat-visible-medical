/*
 * Whether equipment can stand on the ground next to a unit: it lies still and is not dragged,
 * carried or on a stretcher.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Lies still <BOOL>
 */
params ["_unit"];

private _body = (_unit selectionPosition "neck") vectorDiff (_unit selectionPosition "pelvis");
isNull attachedTo _unit
    && {vectorMagnitude velocity _unit < 0.5}
    && {abs ((vectorNormalized (_unit vectorModelToWorldVisual _body)) select 2) < 0.5}
