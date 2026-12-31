use shared::read_text;

fn main() {
    let first = read_text();
    let second = read_text();
    let result: String =
        first.chars().zip(second.chars()).map(|(a, b)| if a == b { '0' } else { '1' }).collect();
    println!("{result}");
}
