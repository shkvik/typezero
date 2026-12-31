use shared::read_text;

fn main() {
    let sum: i64 =
        read_text()[1..].bytes().map(|digit| if digit == b'0' { 9 } else { (digit - b'0') as i64 }).sum();
    println!("{}", sum + 1);
}
