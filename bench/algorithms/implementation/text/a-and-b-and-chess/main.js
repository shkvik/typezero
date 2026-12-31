import { readText } from "../../../shared/shared.js";

const kPieces = "qrbnp";
const kWeights = [9, 5, 3, 3, 1];

function main() {
  let balance = 0;

  for (let row = 0; row < 8; row++) {
    for (const piece of readText()) {
      balance += kWeights[kPieces.toUpperCase().indexOf(piece)] ?? 0;
      balance -= kWeights[kPieces.indexOf(piece)] ?? 0;
    }
  }

  console.log(balance > 0 ? "White" : balance < 0 ? "Black" : "Draw");
}

main();
