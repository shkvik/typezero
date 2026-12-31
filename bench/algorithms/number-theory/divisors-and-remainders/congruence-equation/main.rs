use shared::{power, read_ints};

fn main() {
    let numbers = read_ints();
    let (a, modulo, most) = (numbers[0], numbers[2], numbers[3]);
    let inverse = power(a, modulo - 2, modulo);
    let period = modulo * (modulo - 1);
    let mut value = numbers[1];
    let mut count = 0;

    for index in 1..modulo {
        value = value * inverse % modulo;
        let first = index + (modulo - 1) * (index - value).rem_euclid(modulo);

        if first <= most {
            count += (most - first) / period + 1;
        }
    }

    println!("{count}");
}
