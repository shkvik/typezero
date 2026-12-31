use shared::read_int;

fn main() {
    let mut left = read_int();
    let mut height = 0;
    let mut level = 1;

    while left >= level {
        left -= level;
        height += 1;
        level += height + 1;
    }

    println!("{height}");
}
