use shared::read_pair;

fn main() {
    let (height, width) = read_pair();
    let mut found: Vec<(i64, i64)> = Vec::new();
    let mut side = 1;

    while side <= height.max(width) {
        let other = |limit: i64| limit.min(side * 5 / 4);
        let is_wide = |length: i64| length * 5 >= side * 4;

        if side <= height && is_wide(other(width)) {
            found.push((side, other(width)));
        }
        if side <= width && is_wide(other(height)) {
            found.push((other(height), side));
        }

        side *= 2;
    }

    let best = found.iter().max_by_key(|(height, width)| (height * width, *height)).unwrap();
    println!("{} {}", best.0, best.1);
}
