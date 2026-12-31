use shared::{read_int, read_pair};

fn is_alone(points: &[(i64, i64)], own: usize) -> bool {
    let others: Vec<(i64, i64)> =
        points.iter().enumerate().filter(|(index, _)| *index != own).map(|(_, point)| *point).collect();
    let left = others.iter().map(|(x, _)| *x).min().unwrap();
    let right = others.iter().map(|(x, _)| *x).max().unwrap();
    let low = others.iter().map(|(_, y)| *y).min().unwrap();
    let high = others.iter().map(|(_, y)| *y).max().unwrap();
    right - left == high - low
        && others.iter().all(|(x, y)| *x == left || *x == right || *y == low || *y == high)
}

fn main() {
    let points: Vec<(i64, i64)> = (0..=4 * read_int()).map(|_| read_pair()).collect();
    let alone = (0..points.len()).find(|index| is_alone(&points, *index)).unwrap();
    println!("{} {}", points[alone].0, points[alone].1);
}
