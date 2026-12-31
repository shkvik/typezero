use shared::read_words;
use std::cmp::Ordering;

const OWN: &str = "BERLAND";

#[derive(Clone)]
struct Team {
    name: String,
    games: i64,
    points: i64,
    difference: i64,
    scored: i64,
}

impl Team {
    fn play(&mut self, scored: i64, missed: i64) {
        self.games += 1;
        self.points += match scored.cmp(&missed) {
            Ordering::Greater => 3,
            Ordering::Equal => 1,
            Ordering::Less => 0,
        };

        self.difference += scored - missed;
        self.scored += scored;
    }
}

fn team_of<'a>(teams: &'a mut Vec<Team>, name: &str) -> &'a mut Team {
    let index = teams.iter().position(|team| team.name == name).unwrap_or(teams.len());

    if index == teams.len() {
        teams.push(Team { name: name.to_string(), games: 0, points: 0, difference: 0, scored: 0 });
    }

    &mut teams[index]
}

fn is_enough(teams: &[Team], rival: &str, scored: i64, missed: i64) -> bool {
    let mut results = teams.to_vec();
    team_of(&mut results, OWN).play(scored, missed);
    team_of(&mut results, rival).play(missed, scored);
    results.sort_by_key(|team| (-team.points, -team.difference, -team.scored, team.name.clone()));
    results[..2].iter().any(|team| team.name == OWN)
}

fn main() {
    let mut teams: Vec<Team> = Vec::new();

    for _ in 0..5 {
        let words = read_words();
        let goals: Vec<i64> = words[2].split(':').map(|goals| goals.parse().unwrap()).collect();
        team_of(&mut teams, &words[0]).play(goals[0], goals[1]);
        team_of(&mut teams, &words[1]).play(goals[1], goals[0]);
    }

    let rival = teams.iter().find(|team| team.games == 2 && team.name != OWN).unwrap().name.clone();

    for difference in 1..=60 {
        for missed in 0..=60 {
            if is_enough(&teams, &rival, missed + difference, missed) {
                println!("{}:{}", missed + difference, missed);

                return;
            }
        }
    }

    println!("IMPOSSIBLE");
}
