use shared::{read_int, read_pair};

fn main() {
    let teams: Vec<(i64, i64)> = (0..read_int()).map(|_| read_pair()).collect();
    let games: usize =
        teams.iter().map(|(home, _)| teams.iter().filter(|(_, guest)| guest == home).count()).sum();
    println!("{games}");
}
