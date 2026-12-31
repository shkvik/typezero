use shared::read_int;
use std::collections::BTreeSet;

fn value(people: i64, step: i64) -> i64 {
    let touched = people / step;
    touched * (2 + (touched - 1) * step) / 2
}

fn main() {
    let people = read_int();
    let mut values = BTreeSet::new();
    let mut step = 1;

    while step * step <= people {
        if people % step == 0 {
            values.insert(value(people, step));
            values.insert(value(people, people / step));
        }

        step += 1;
    }

    let texts: Vec<String> = values.iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
