import { readPair } from "../../shared/shared.js";

const [ships, bases] = readPair();

console.log(ships === bases ? "Yes" : "No");
