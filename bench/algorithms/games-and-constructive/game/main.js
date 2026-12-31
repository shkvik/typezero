import { readPair } from "../../shared/shared.js";

const [first, second] = readPair();

console.log(first > second ? "First" : "Second");
