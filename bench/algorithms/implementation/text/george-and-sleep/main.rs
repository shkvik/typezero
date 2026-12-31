use shared::read_text;

fn read_minutes() -> i64 {
    let time = read_text();
    time[..2].parse::<i64>().unwrap() * 60 + time[3..].parse::<i64>().unwrap()
}

fn main() {
    let now = read_minutes();
    let time = (now - read_minutes() + 1440) % 1440;
    println!("{:02}:{:02}", time / 60, time % 60);
}
