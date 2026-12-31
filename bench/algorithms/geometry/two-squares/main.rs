use shared::read_ints;

/// The least and the largest coordinate along each axis.
fn bounds(points: &[i64]) -> [(i64, i64); 2] {
    [0, 1].map(|axis| {
        let along: Vec<i64> = points.iter().skip(axis).step_by(2).copied().collect();
        (*along.iter().min().unwrap(), *along.iter().max().unwrap())
    })
}

fn main() {
    let [first_x, first_y] = bounds(&read_ints());
    let [second_x, second_y] = bounds(&read_ints());
    let (middle, height) = ((second_x.0 + second_x.1) / 2, (second_y.0 + second_y.1) / 2);
    let radius = second_x.1 - middle;
    let mut is_common = false;

    for x in first_x.0..=first_x.1 {
        for y in first_y.0..=first_y.1 {
            is_common |= (x - middle).abs() + (y - height).abs() <= radius;
        }
    }

    println!("{}", if is_common { "YES" } else { "NO" });
}
