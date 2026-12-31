use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut numbers = read_ints();
    numbers.sort();
    let mut least: Vec<i64> = Vec::new();

    for number in numbers {
        if least.iter().all(|first| number % first != 0) {
            least.push(number);
        }
    }

    println!("{}", least.len());
}
