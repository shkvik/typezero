import { readInt, readInts } from "../../shared/shared.js";

const count = readInt();
const piles = readInts();
const smallest = piles.reduce((least, pile) => Math.min(least, pile), 100);
const same = piles.filter((pile) => pile === smallest);

console.log(same.length > Math.trunc(count / 2) ? "Bob" : "Alice");
