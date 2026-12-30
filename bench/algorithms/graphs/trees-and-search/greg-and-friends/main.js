function crossRiver(limit, weights) {
  const modulo = 1000000007n;
  const allLight = weights.filter((weight) => weight === 50).length;
  const allHeavy = weights.length - allLight;
  const choices = [[1n]];
  const rides = new Map();
  const ways = new Map();
  const queue = [{ light: allLight, heavy: allHeavy, isHere: true }];

  for (let size = 1; size <= weights.length; size++) {
    const row = [1n];

    for (let taken = 1; taken <= size; taken++) {
      const without = choices[size - 1][taken] ?? 0n;
      const withIt = choices[size - 1][taken - 1];

      row.push((without + withIt) % modulo);
    }

    choices.push(row);
  }

  rides.set(`${allLight} ${allHeavy} true`, 0);
  ways.set(`${allLight} ${allHeavy} true`, 1n);

  for (let at = 0; at < queue.length; at++) {
    const state = queue[at];
    const key = `${state.light} ${state.heavy} ${state.isHere}`;
    const ridesHere = rides.get(key);
    const waysHere = ways.get(key);
    const light = state.isHere ? state.light : allLight - state.light;
    const heavy = state.isHere ? state.heavy : allHeavy - state.heavy;
    const sign = state.isHere ? -1 : 1;

    for (let first = 0; first <= light; first++) {
      for (let second = 0; second <= heavy; second++) {
        const weight = first * 50 + second * 100;
        if (weight === 0 || weight > limit) {
          continue;
        }

        const next = {
          light: state.light + sign * first,
          heavy: state.heavy + sign * second,
          isHere: !state.isHere,
        };
        const nextKey = `${next.light} ${next.heavy} ${next.isHere}`;
        const known = rides.get(nextKey);

        if (known === undefined) {
          rides.set(nextKey, ridesHere + 1);
          queue.push(next);
        }
        if (known === undefined || known === ridesHere + 1) {
          const boats = choices[light][first] * choices[heavy][second];
          const before = ways.get(nextKey) ?? 0n;

          ways.set(nextKey, (before + waysHere * boats) % modulo);
        }
      }
    }
  }

  return [rides.get("0 0 false") ?? -1, Number(ways.get("0 0 false") ?? 0n)];
}
