import { readInt, readWords } from "../../shared/shared.js";

const guesses = Array.from({ length: readInt() }, () => {
  const [digits = "", bulls = "", cows = ""] = readWords();

  return {
    digits,
    bulls: Number(bulls),
    cows: Number(cows),
  };
});

function fits(secret, guess) {
  let bulls = 0;
  let cows = 0;

  for (const [place, digit] of [...secret].entries()) {
    if (guess.digits[place] === digit) {
      bulls++;
    } else if (guess.digits.includes(digit)) {
      cows++;
    }
  }

  return bulls === guess.bulls && cows === guess.cows;
}

const secrets = Array.from({ length: 10000 }, (_, value) =>
  String(value).padStart(4, "0"),
)
  .filter((secret) => new Set(secret).size === 4)
  .filter((secret) => guesses.every((guess) => fits(secret, guess)));

switch (secrets.length) {
  case 0:
    console.log("Incorrect data");
    break;
  case 1:
    console.log(secrets[0] ?? "");
    break;
  default:
    console.log("Need more data");
}
