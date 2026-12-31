use shared::{read_int, read_pair};

fn main() {
    let step = read_int();
    let (hours, minutes) = read_pair();
    let mut time = hours * 60 + minutes;
    let mut presses = 0;

    while time / 60 % 10 != 7 && time % 60 % 10 != 7 {
        time = (time - step + 1440) % 1440;
        presses += 1;
    }

    println!("{presses}");
}
