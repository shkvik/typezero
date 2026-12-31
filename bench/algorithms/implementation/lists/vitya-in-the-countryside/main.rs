use shared::{at, read_int, read_ints};

fn main() {
    let days = read_int();
    let sizes = read_ints();
    let last = at(&sizes, days - 1);
    let answer = match last {
        15 => "DOWN",
        0 => "UP",
        _ if days == 1 => "-1",
        _ if last > at(&sizes, days - 2) => "UP",
        _ => "DOWN",
    };

    println!("{answer}");
}
