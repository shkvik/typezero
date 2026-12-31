import { readInt } from "../../../shared/shared.js";

function build(most) {
  if (most === 0) {
    return { blocks: 0, volume: 0 };
  }

  let side = Math.max(1, Math.trunc(Math.trunc(Math.cbrt(most))) - 1);

  while ((side + 1) * (side + 1) * (side + 1) <= most) {
    side++;
  }

  const cube = side * side * side;
  const first = build(most - cube);
  const whole = first.volume + cube;

  if (side === 1) {
    return { blocks: first.blocks + 1, volume: whole };
  }

  const small = (side - 1) * (side - 1) * (side - 1);
  const second = build(cube - 1 - small);
  const isSecond =
    second.blocks > first.blocks ||
    (second.blocks === first.blocks && second.volume + small > whole);

  return isSecond
    ? { blocks: second.blocks + 1, volume: second.volume + small }
    : { blocks: first.blocks + 1, volume: whole };
}

const { blocks, volume } = build(readInt());

console.log(`${blocks} ${volume}`);
