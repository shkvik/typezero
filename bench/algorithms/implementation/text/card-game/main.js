import { readText, readWords } from "../../../shared/shared.js";

const kRanks = "6789TJQKA";
const trump = readText();
const [first = "", second = ""] = readWords();
const rank = (card) => kRanks.indexOf(card.slice(0, 1));
const suit = (card) => card.slice(1);
const beats =
  suit(first) === suit(second)
    ? rank(first) > rank(second)
    : suit(first) === trump;

console.log(beats ? "YES" : "NO");
