import { readTriple } from "../../../shared/shared.js";

const [people, wizards, percent] = readTriple();

console.log(Math.max(0, Math.trunc((people * percent + 99) / 100) - wizards));
