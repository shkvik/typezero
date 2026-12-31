use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let modulo = numbers[2];
    let mut places = vec![None; modulo as usize];
    let mut value = numbers[3];

    for step in 0.. {
        if let Some(first) = places[value as usize] {
            println!("{}", step - first);

            return;
        }

        places[value as usize] = Some(step);
        value = (numbers[0] * value + numbers[1]) % modulo;
    }
}
