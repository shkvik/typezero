function minTax(income) {
  const isPrime = (value) => {
    for (let divisor = 2; divisor * divisor <= value; divisor++) {
      if (value % divisor === 0) {
        return false;
      }
    }

    return value > 1;
  };

  if (isPrime(income)) {
    return 1;
  }
  if (income % 2 === 0 || isPrime(income - 2)) {
    return 2;
  }

  return 3;
}
