use shared::read_pair;

fn main() {
    let (count, place) = read_pair();
    let mut teams: Vec<(i64, i64)> = (0..count).map(|_| read_pair()).collect();
    teams.sort_by_key(|(solved, penalty)| (-solved, *penalty));
    let wanted = teams[place as usize - 1];
    println!("{}", teams.iter().filter(|team| **team == wanted).count());
}
