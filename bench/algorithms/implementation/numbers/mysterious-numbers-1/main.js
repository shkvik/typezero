import { readWords } from "../../../shared/shared.js";

const [first = "0", second = "0"] = readWords();
const mirrored = [...second].reverse().join("");

console.log(Number(first) + Number(mirrored));
