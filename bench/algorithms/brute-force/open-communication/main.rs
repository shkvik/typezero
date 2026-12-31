use shared::{read_ints, read_pair};
use std::collections::HashSet;

type Couple = [i64; 2];

fn couples() -> Vec<Couple> {
    read_ints().chunks(2).map(|pair| [pair[0], pair[1]]).collect()
}

fn seen(own: &Couple, others: &[Couple]) -> HashSet<i64> {
    let mut found = HashSet::new();

    for other in others {
        let same: Vec<i64> = own.iter().copied().filter(|number| other.contains(number)).collect();

        if same.len() == 1 {
            found.insert(same[0]);
        }
    }

    found
}

fn main() {
    read_pair();
    let first = couples();
    let second = couples();
    let known: HashSet<i64> = first.iter().flat_map(|own| seen(own, &second)).collect();

    if known.len() == 1 {
        println!("{}", known.iter().next().unwrap());

        return;
    }

    let is_clear =
        |own: &[Couple], others: &[Couple]| own.iter().all(|couple| seen(couple, others).len() <= 1);
    println!("{}", if is_clear(&first, &second) && is_clear(&second, &first) { 0 } else { -1 });
}
