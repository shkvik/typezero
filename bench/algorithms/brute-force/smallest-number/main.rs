use shared::{read_ints, read_words};

fn smallest(numbers: &[i64], signs: &[String]) -> i64 {
    if signs.is_empty() {
        return numbers[0];
    }

    let mut best = i64::MAX;

    for i in 0..numbers.len() {
        for j in i + 1..numbers.len() {
            let mut rest = numbers.to_vec();
            let other = rest.remove(j);
            let one = rest.remove(i);
            rest.push(if signs[0] == "+" { one + other } else { one * other });
            best = best.min(smallest(&rest, &signs[1..]));
        }
    }

    best
}

fn main() {
    println!("{}", smallest(&read_ints(), &read_words()));
}
