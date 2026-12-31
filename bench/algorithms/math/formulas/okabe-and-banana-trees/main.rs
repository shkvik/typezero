use shared::read_pair;

fn main() {
    let (slope, height) = read_pair();
    let mut best = 0;

    for y in 0..=height {
        let x = slope * (height - y);
        best = best.max((x + 1) * (y + 1) * (x + y) / 2);
    }

    println!("{best}");
}
