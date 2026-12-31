import { readWords } from "../../../shared/shared.js";

const [first = "", last = ""] = readWords();

console.log(first === last ? first : "1");
