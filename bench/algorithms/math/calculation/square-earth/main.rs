use shared::read_ints;

fn place(side: i64, x: i64, y: i64) -> i64 {
    if y == 0 {
        x
    } else if x == side {
        side + y
    } else if y == side {
        3 * side - x
    } else {
        4 * side - y
    }
}

fn main() {
    let numbers = read_ints();
    let side = numbers[0];
    let distance = (place(side, numbers[1], numbers[2]) - place(side, numbers[3], numbers[4])).abs();
    println!("{}", distance.min(4 * side - distance));
}
