use shared::read_int;

const SIZE: usize = 1_000_000;

fn reversed(value: usize) -> usize {
    let mut left = value;
    let mut result = 0;

    while left > 0 {
        result = result * 10 + left % 10;
        left /= 10;
    }

    result
}

fn main() {
    let mut is_prime = vec![true; SIZE];
    is_prime[0] = false;
    is_prime[1] = false;

    for prime in 2..1000 {
        if is_prime[prime] {
            for place in (prime * prime..SIZE).step_by(prime) {
                is_prime[place] = false;
            }
        }
    }

    let is_emirp = |value: &usize| {
        let other = reversed(*value);
        is_prime[*value] && other != *value && is_prime[other]
    };

    println!("{}", (2..SIZE).filter(is_emirp).nth(read_int() as usize - 1).unwrap());
}
