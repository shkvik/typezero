use shared::read_pair;

const SIZE: usize = 1_300_000;

fn is_palindrome(value: usize) -> bool {
    let mut left = value;
    let mut backwards = 0;

    while left > 0 {
        backwards = backwards * 10 + left % 10;
        left /= 10;
    }

    backwards == value
}

fn main() {
    let (top, bottom) = read_pair();
    let mut is_composite = vec![false; SIZE];
    let mut primes = 0;
    let mut palindromes = 0;
    let mut best = 0;

    for value in 1..SIZE {
        if value > 1 && !is_composite[value] {
            primes += 1;

            for place in (value * value..SIZE).step_by(value) {
                is_composite[place] = true;
            }
        }

        palindromes += is_palindrome(value) as i64;

        if primes * bottom <= top * palindromes {
            best = value;
        }
    }

    println!("{best}");
}
