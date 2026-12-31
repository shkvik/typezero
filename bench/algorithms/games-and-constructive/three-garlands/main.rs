use shared::read_ints;

fn main() {
    let mut intervals = read_ints();
    intervals.sort();
    let is_possible =
        intervals[0] == 1 || intervals[..2] == [2, 2] || intervals == [3, 3, 3] || intervals == [2, 4, 4];
    println!("{}", if is_possible { "YES" } else { "NO" });
}
