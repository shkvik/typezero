use shared::read_int;
use std::collections::HashSet;

fn main() {
    let mut number = read_int();
    let mut seen = HashSet::new();

    while seen.insert(number) {
        number += 1;

        while number % 10 == 0 {
            number /= 10;
        }
    }

    println!("{}", seen.len());
}
