use shared::read_pair;

fn turns(sides: (i64, i64)) -> [(i64, i64); 2] {
    [sides, (sides.1, sides.0)]
}

fn main() {
    let board = read_pair();
    let first = read_pair();
    let second = read_pair();
    let mut fits = false;

    for one in turns(first) {
        for other in turns(second) {
            for (width, height) in turns(board) {
                fits |= one.0 + other.0 <= width && one.1.max(other.1) <= height;
            }
        }
    }

    println!("{}", if fits { "YES" } else { "NO" });
}
