// Entry of the add-in: binds each function of the namespace RICEMATH.CIRCUITS.
import { functions } from "./generated.ts";
import { register } from "./runtime.ts";

register(functions);
export { functions };
