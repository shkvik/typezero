use shared::read_ints;

/// If a circle does not meet the ring whose center is so far away.
fn is_clean(squared: i64, radius: i64, ring: &[i64]) -> bool {
    let (around, inside) = (radius - ring[3], ring[2] - radius);
    squared >= (radius + ring[3]) * (radius + ring[3])
        || around >= 0 && around * around >= squared
        || inside >= 0 && inside * inside >= squared
}

fn main() {
    let one = read_ints();
    let other = read_ints();
    let (x, y) = (one[0] - other[0], one[1] - other[1]);
    let squared = x * x + y * y;
    let contours = [(one[2], &other), (one[3], &other), (other[2], &one), (other[3], &one)];
    println!("{}", contours.iter().filter(|(radius, ring)| is_clean(squared, *radius, ring)).count());
}
