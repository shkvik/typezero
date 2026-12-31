import { readInt } from "../../../shared/shared.js";

const sections = readInt();
const ones = Math.max(0, Math.trunc(sections / 2) - (sections % 2));

console.log(`${sections % 2 === 1 ? "7" : ""}${"1".repeat(ones)}`);
