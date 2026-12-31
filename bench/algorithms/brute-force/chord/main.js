import { readWords } from "../../shared/shared.js";

const kNotes = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "B", "H"];
const places = readWords().map((note) => kNotes.indexOf(note));

function has(first, second) {
  return places.some(
    (place) =>
      places.includes((place + first) % 12) &&
      places.includes((place + first + second) % 12),
  );
}

console.log(has(4, 3) ? "major" : has(3, 4) ? "minor" : "strange");
