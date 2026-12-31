use shared::{read_ints, read_pair};

fn sums_of(list: &[i64], modulo: i64) -> Vec<i64> {
    let mut sums = vec![0];

    for number in list {
        for index in 0..sums.len() {
            sums.push((sums[index] + number) % modulo);
        }
    }

    sums.sort();
    sums
}

fn main() {
    let (_, modulo) = read_pair();
    let numbers = read_ints();
    let half = numbers.len() / 2;
    let first = sums_of(&numbers[..half], modulo);
    let second = sums_of(&numbers[half..], modulo);
    let mut place = second.len() - 1;
    let mut best = first[first.len() - 1] + second[place] - modulo;

    for own in first {
        while place > 0 && own + second[place] >= modulo {
            place -= 1;
        }
        if own + second[place] < modulo {
            best = best.max(own + second[place]);
        }
    }

    println!("{best}");
}
