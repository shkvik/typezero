import { readText } from "../../../shared/shared.js";

const gestures = [readText(), readText(), readText()];
const beats = (one, other) =>
  (one === "rock" && other === "scissors") ||
  (one === "scissors" && other === "paper") ||
  (one === "paper" && other === "rock");
const winner = gestures.findIndex((own, index) =>
  gestures.every((other, place) => place === index || beats(own, other)),
);

console.log("FMS".at(winner >= 0 ? winner : 5) ?? "?");
