import { readTriple } from "../../../shared/shared.js";

const [people, ahead, behind] = readTriple();

console.log(people - Math.max(ahead + 1, people - behind) + 1);
