import { readBigInt } from "../../shared/shared.js";

const angle = ((readBigInt() % 360n) + 360n) % 360n;

console.log(String(angle === 315n ? 0n : ((angle + 44n) / 90n) % 4n));
