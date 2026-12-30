function countStrings(length, operations) {
  let ways = new Map([["a", 1]]);
  let total = 0;

  for (let size = 1; size < length; size++) {
    const next = new Map();

    for (const operation of operations) {
      const first = operation[0].charAt(0);
      const known = next.get(first) ?? 0;
      const added = ways.get(operation[1]) ?? 0;

      next.set(first, known + added);
    }

    ways = next;
  }

  for (const count of ways.values()) {
    total += count;
  }

  return total;
}
