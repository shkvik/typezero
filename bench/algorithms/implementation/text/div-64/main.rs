use shared::read_text;

fn main() {
    let digits = read_text();
    let zeroes = digits.trim_start_matches('0').matches('0').count();
    println!("{}", if zeroes >= 6 { "yes" } else { "no" });
}
