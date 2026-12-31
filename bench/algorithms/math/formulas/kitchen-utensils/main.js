import { readInts, readPair } from "../../../shared/shared.js";

const [left, guests] = readPair();
const utensils = readInts();
const kinds = [...new Set(utensils)];
const dishes = Math.max(
  0,
  ...kinds.map((kind) => {
    const count = utensils.filter((own) => own === kind).length;

    return guests > 0 ? Math.trunc((count + guests - 1) / guests) : 0;
  }),
);

console.log(kinds.length * dishes * guests - left);
