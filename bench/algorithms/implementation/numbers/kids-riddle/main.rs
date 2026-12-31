use shared::read_int;

fn holes_of(digit: char) -> i64 {
    match digit {
        '0' | '4' | '6' | '9' | 'a' | 'd' => 1,
        '8' | 'b' => 2,
        _ => 0,
    }
}

fn main() {
    println!("{}", format!("{:x}", read_int()).chars().map(holes_of).sum::<i64>());
}
