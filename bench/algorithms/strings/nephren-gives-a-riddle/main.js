function findLetters(questions) {
  const zero =
    "What are you doing at the end of the world? Are you busy? Will you save us?";
  const head = 'What are you doing while sending "';
  const middle = '"? Are you busy? Will you send "';
  const tail = '"?';
  const most = 1000000000000000000n;
  const headLength = BigInt(head.length);
  const middleLength = BigInt(middle.length);
  const lengths = [BigInt(zero.length)];
  let length = lengths[0];
  let answer = "";

  while (length < most) {
    length = length * 2n + headLength + middleLength + BigInt(tail.length);
    lengths.push(length);
  }

  for (const question of questions) {
    let level = question[0];
    let at = question[1] - 1n;
    let letter = at < (lengths[level] ?? most) ? "" : ".";

    while (letter === "") {
      if (level === 0) {
        letter = zero.charAt(Number(at));
        break;
      }
      if (at < headLength) {
        letter = head.charAt(Number(at));
        break;
      }

      level -= 1;
      at -= headLength;

      const inner = lengths[level] ?? most;
      if (at < inner) {
        continue;
      }

      at -= inner;

      if (at < middleLength) {
        letter = middle.charAt(Number(at));
        break;
      }

      at -= middleLength;

      if (at >= inner) {
        letter = tail.charAt(Number(at - inner));
      }
    }

    answer += letter;
  }

  return answer;
}
