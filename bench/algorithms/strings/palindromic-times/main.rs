use shared::read_text;

fn main() {
    let clock = read_text();
    let start = clock[..2].parse::<i64>().unwrap() * 60 + clock[3..].parse::<i64>().unwrap();
    let is_palindrome = |time: &i64| time / 60 == time % 60 % 10 * 10 + time % 60 / 10;
    let time = (start + 1..).map(|time| time % 1440).find(is_palindrome).unwrap();
    println!("{:02}:{:02}", time / 60, time % 60);
}
