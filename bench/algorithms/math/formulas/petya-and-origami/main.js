import { readPair } from "../../../shared/shared.js";

const [friends, sheets] = readPair();
const books = [2, 5, 8].map((count) =>
  sheets > 0 ? Math.trunc((count * friends + sheets - 1) / sheets) : 0,
);

console.log(books.reduce((sum, count) => sum + count, 0));
