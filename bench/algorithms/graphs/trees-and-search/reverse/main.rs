use shared::read_pair;

fn turned(text: &str) -> String {
    text.chars().rev().collect()
}

/// Tells if the goal is the core with only ones on both sides.
fn is_reached(goal: &str, core: &str) -> bool {
    (0..=goal.len()).any(|place| {
        let (before, rest) = goal.split_at(place);
        let after = rest.strip_prefix(core);
        !before.contains('0') && after.is_some_and(|after| !after.contains('0'))
    })
}

fn main() {
    let (from, to) = read_pair();
    let start = format!("{from:b}");
    let goal = format!("{to:b}");
    let stripped = start.trim_end_matches('0');
    let longer = format!("{start}1");
    let cores = [stripped, &turned(stripped), &longer, &turned(&longer)];
    let is_possible = from == to || cores.iter().any(|core| is_reached(&goal, core));
    println!("{}", if is_possible { "YES" } else { "NO" });
}
