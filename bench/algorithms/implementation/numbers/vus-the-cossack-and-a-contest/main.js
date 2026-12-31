import { readTriple } from "../../../shared/shared.js";

const [people, pens, notebooks] = readTriple();
const isEnough = [pens, notebooks].every((gifts) => gifts >= people);

console.log(isEnough ? "Yes" : "No");
