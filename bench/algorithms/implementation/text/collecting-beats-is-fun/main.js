import { readInt, readText } from "../../../shared/shared.js";

const hand = readInt();
const panels = [...readText(), ...readText(), ...readText(), ...readText()];
const canPress = panels.every(
  (panel) =>
    panel === "." ||
    panels.filter((other) => other === panel).length <= 2 * hand,
);

console.log(canPress ? "YES" : "NO");
