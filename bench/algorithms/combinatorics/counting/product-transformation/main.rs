use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (size, steps, base, modulo) = (numbers[0] as usize, numbers[1], numbers[2], numbers[3]);
    let mut powers = vec![1];
    let mut value = base % modulo;

    while value != 1 {
        powers.push(value);
        value = value * base % modulo;
    }

    let order = powers.len() as i64;
    let mut inverses = vec![0, 1];

    for index in 2..=size {
        let number = index as i64;
        inverses.push((order - order / number) * inverses[(order % number) as usize] % order);
    }

    let mut result = Vec::new();
    let mut choose = 1;
    let mut exponent = 0;

    for index in 0..size {
        exponent = (exponent + choose) % order;
        result.push(powers[exponent as usize].to_string());
        choose = choose * (steps - index as i64).max(0) % order * inverses[index + 1] % order;
    }

    result.reverse();
    println!("{}", result.join(" "));
}
