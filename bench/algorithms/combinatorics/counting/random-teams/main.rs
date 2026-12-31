use shared::read_pair;

fn pairs(count: i64) -> i64 {
    count * (count - 1) / 2
}

fn main() {
    let (people, teams) = read_pair();
    let (size, extra) = (people / teams, people % teams);
    let least = extra * pairs(size + 1) + (teams - extra) * pairs(size);
    println!("{least} {}", pairs(people - teams + 1));
}
