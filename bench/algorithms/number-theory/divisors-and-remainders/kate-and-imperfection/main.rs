use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut largest = vec![1; size + 1];

    for divisor in 1..=size {
        for multiple in (2 * divisor..=size).step_by(divisor) {
            largest[multiple] = divisor;
        }
    }

    largest[2..].sort();
    let texts: Vec<String> = largest[2..].iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
