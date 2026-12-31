import { readText } from "../../../shared/shared.js";

const keys = [...readText(), ...readText(), ...readText()];
const isSymmetric = keys.every((key, index) => key === keys[8 - index]);

console.log(isSymmetric ? "YES" : "NO");
