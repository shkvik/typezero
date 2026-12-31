import { readText } from "../../../shared/shared.js";

const lucky = [...readText()].filter((digit) => digit === "4" || digit === "7");

console.log(lucky.length === 4 || lucky.length === 7 ? "YES" : "NO");
