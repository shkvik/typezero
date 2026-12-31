use shared::{read_int, read_ints};

fn main() {
    let corners: Vec<Vec<i64>> = (0..read_int()).map(|_| read_ints()).collect();
    let area: i64 = corners.iter().map(|own| (own[2] - own[0]) * (own[3] - own[1])).sum();
    let least = |index: usize| corners.iter().map(|own| own[index]).min().unwrap();
    let most = |index: usize| corners.iter().map(|own| own[index]).max().unwrap();
    let width = most(2) - least(0);
    let height = most(3) - least(1);
    println!("{}", if width == height && area == width * height { "YES" } else { "NO" });
}
