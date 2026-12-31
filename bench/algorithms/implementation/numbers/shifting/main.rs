use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut numbers: Vec<usize> = (1..=2 * size).collect();

    for step in 2..=size {
        let start = step - 2;
        let mut last = numbers[start];

        for place in (start + step..start + size).step_by(step) {
            last = std::mem::replace(&mut numbers[place], last);
        }

        numbers[start + size] = last;
    }

    let words: Vec<String> =
        numbers[size - 1..2 * size - 1].iter().map(|number| number.to_string()).collect();
    println!("{}", words.join(" "));
}
