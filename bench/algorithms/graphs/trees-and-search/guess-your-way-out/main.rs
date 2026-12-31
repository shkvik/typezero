use shared::read_pair;

fn main() {
    let (height, exit) = read_pair();
    let mut visited = 0;
    let mut direction = 0;

    for level in (1..=height).rev() {
        if (exit - 1) >> (level - 1) & 1 == direction {
            visited += 1;
            direction = 1 - direction;
        } else {
            visited += 1i64 << level;
        }
    }

    println!("{visited}");
}
