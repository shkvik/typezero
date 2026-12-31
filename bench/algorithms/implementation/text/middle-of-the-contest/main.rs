use shared::read_text;

fn read_minutes() -> i64 {
    let time = read_text();
    time[..2].parse::<i64>().unwrap() * 60 + time[3..].parse::<i64>().unwrap()
}

fn main() {
    let middle = (read_minutes() + read_minutes()) / 2;
    println!("{:02}:{:02}", middle / 60, middle % 60);
}
