use shared::read_pair;

#[derive(Clone, Copy)]
struct Team {
    defence: i64,
    attack: i64,
}

impl Team {
    fn beats(self, other: Team) -> bool {
        self.defence > other.attack && self.attack > other.defence
    }
}

fn read_teams() -> [Team; 2] {
    let first = read_pair();
    let second = read_pair();
    [Team { defence: first.0, attack: second.1 }, Team { defence: second.0, attack: first.1 }]
}

fn main() {
    let first = read_teams();
    let second = read_teams();

    if first.iter().any(|team| second.iter().all(|other| team.beats(*other))) {
        println!("Team 1");
    } else if first.iter().all(|team| second.iter().any(|other| other.beats(*team))) {
        println!("Team 2");
    } else {
        println!("Draw");
    }
}
