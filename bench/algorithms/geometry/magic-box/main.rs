use shared::{read_ints, read_triple};

fn main() {
    let (x, y, z) = read_triple();
    let (x1, y1, z1) = read_triple();
    let faces = read_ints();
    let mut sum = 0;

    for (index, (place, side)) in [(y, y1), (z, z1), (x, x1)].iter().enumerate() {
        if *place < 0 {
            sum += faces[2 * index];
        }
        if place > side {
            sum += faces[2 * index + 1];
        }
    }

    println!("{sum}");
}
