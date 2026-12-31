use shared::{read_int, read_text};

fn main() {
    let clock = read_text();
    let minutes = clock[..2].parse::<i64>().unwrap() * 60 + clock[3..].parse::<i64>().unwrap();
    let later = minutes + read_int();
    println!("{:02}:{:02}", later / 60 % 24, later % 60);
}
