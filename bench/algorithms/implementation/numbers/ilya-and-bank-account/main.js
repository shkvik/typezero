import { maxBig, readBigInt } from "../../../shared/shared.js";

const state = readBigInt();

console.log(
  String(maxBig(state, state / 10n, (state / 100n) * 10n + (state % 10n))),
);
