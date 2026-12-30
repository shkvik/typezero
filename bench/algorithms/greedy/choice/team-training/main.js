function maxTeams(experienced, newbies) {
  const byThree = Math.floor((experienced + newbies) / 3);

  return Math.min(experienced, newbies, byThree);
}
