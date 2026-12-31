use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut divisors = vec![0; size + 1];
    let mut count = 0;

    for number in 2..=size {
        if divisors[number] == 0 {
            for multiple in (2 * number..=size).step_by(number) {
                divisors[multiple] += 1;
            }
        }
        if divisors[number] == 2 {
            count += 1;
        }
    }

    println!("{count}");
}
