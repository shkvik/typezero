function canBuildTree(sizes) {
  const inner = sizes.filter((size) => size > 1);
  const leaves = sizes.length - inner.length;
  const free = [sizes.length - 1];
  const sons = [0];

  if (sizes.length === 1) {
    return leaves === 1;
  }

  inner.sort((first, second) => second - first);

  if (leaves <= inner.length || inner[0] !== sizes.length) {
    return false;
  }

  const place = (index) => {
    if (index === inner.length) {
      return free.every((places, at) => places + sons[at] >= 2);
    }

    const size = inner[index];

    for (let parent = 0; parent < index; parent++) {
      if (free[parent] < size) {
        continue;
      }

      free[parent] -= size;
      sons[parent] += 1;
      free.push(size - 1);
      sons.push(0);

      if (place(index + 1)) {
        return true;
      }

      free.pop();
      sons.pop();
      free[parent] += size;
      sons[parent] -= 1;
    }

    return false;
  };

  return place(1);
}
