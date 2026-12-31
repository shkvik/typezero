use shared::read_int;
use std::collections::BTreeSet;

fn main() {
    for _ in 0..read_int() {
        let rating = read_int();
        let mut values = BTreeSet::from([0]);
        let mut people = 1;

        while people * people <= rating {
            values.insert(people);
            values.insert(rating / people);
            people += 1;
        }

        let texts: Vec<String> = values.iter().map(|value| value.to_string()).collect();
        println!("{}\n{}", texts.len(), texts.join(" "));
    }
}
