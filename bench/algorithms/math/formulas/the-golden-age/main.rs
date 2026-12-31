use shared::read_ints;

fn powers_of(base: i64, high: i64) -> Vec<i64> {
    let mut list = vec![1];
    let mut last = 1;

    while last <= high / base {
        last *= base;
        list.push(last);
    }

    list
}

fn main() {
    let numbers = read_ints();
    let (x, y, low, high) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut unlucky = vec![low - 1, high + 1];

    for first in powers_of(x, high) {
        for second in powers_of(y, high) {
            if (low..=high).contains(&(first + second)) {
                unlucky.push(first + second);
            }
        }
    }

    unlucky.sort();
    let best = unlucky.windows(2).map(|pair| pair[1] - pair[0] - 1).max();
    println!("{}", best.unwrap().max(0));
}
