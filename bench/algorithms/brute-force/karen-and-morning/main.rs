use shared::read_text;

fn main() {
    let time = read_text();
    let start: i64 = time[..2].parse::<i64>().unwrap() * 60 + time[3..].parse::<i64>().unwrap();
    let is_mirror = |slept: &i64| {
        let now = (start + slept) % 1440;
        now / 60 == now % 10 * 10 + now % 60 / 10
    };

    println!("{}", (0..).find(is_mirror).unwrap());
}
