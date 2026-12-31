import { readText } from "../../shared/shared.js";

const kLetters = "abcdefghijklmnopqrstuvwxyz";
const places = [...("a" + readText())].map((letter) =>
  kLetters.indexOf(letter),
);
const turns = places.slice(1).map((place, index) => {
  const distance = Math.abs(place - (places[index] ?? 0));

  return Math.min(distance, 26 - distance);
});

console.log(turns.reduce((sum, turn) => sum + turn, 0));
