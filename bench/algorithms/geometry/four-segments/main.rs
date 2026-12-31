use shared::read_ints;

fn main() {
    let mut segments: Vec<[i64; 4]> = Vec::new();

    for _ in 0..4 {
        let ends = read_ints();
        let (x1, y1, x2, y2) = (ends[0], ends[1], ends[2], ends[3]);
        segments.push([x1.min(x2), y1.min(y2), x1.max(x2), y1.max(y2)]);
    }

    let left = segments.iter().map(|segment| segment[0]).min().unwrap();
    let low = segments.iter().map(|segment| segment[1]).min().unwrap();
    let right = segments.iter().map(|segment| segment[2]).max().unwrap();
    let high = segments.iter().map(|segment| segment[3]).max().unwrap();
    let sides = [
        [left, low, right, low],
        [left, high, right, high],
        [left, low, left, high],
        [right, low, right, high],
    ];
    let is_whole = left < right && low < high && sides.iter().all(|side| segments.contains(side));
    println!("{}", if is_whole { "YES" } else { "NO" });
}
