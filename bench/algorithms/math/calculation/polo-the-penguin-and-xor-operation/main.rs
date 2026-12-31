use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut numbers: Vec<Option<usize>> = vec![None; size + 1];

    for number in (0..=size).rev() {
        if numbers[number].is_some() {
            continue;
        }

        let mut whole = 1;

        while whole <= number {
            whole *= 2;
        }

        let other = number ^ (whole - 1);
        numbers[number] = Some(other);
        numbers[other] = Some(number);
    }

    let words: Vec<String> = numbers.iter().map(|number| number.unwrap().to_string()).collect();
    println!("{}\n{}", size * (size + 1), words.join(" "));
}
