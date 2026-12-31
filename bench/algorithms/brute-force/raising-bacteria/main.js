import { readInt } from "../../shared/shared.js";

console.log([...readInt().toString(2)].filter((bit) => bit === "1").length);
