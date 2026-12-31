use shared::read_text;
use std::collections::{HashSet, VecDeque};

const TURNS: [[usize; 6]; 2] = [[2, 3, 1, 0, 4, 5], [0, 1, 4, 5, 3, 2]];

fn arrange(text: &str, rest: &str, orders: &mut HashSet<String>) {
    if rest.is_empty() {
        orders.insert(text.to_string());
    }

    for (index, gem) in rest.char_indices() {
        if rest.find(gem) == Some(index) {
            arrange(&format!("{text}{gem}"), &format!("{}{}", &rest[..index], &rest[index + 1..]), orders);
        }
    }
}

fn main() {
    let mut orders = HashSet::new();
    arrange("", &read_text(), &mut orders);
    let mut visited: HashSet<String> = HashSet::new();
    let mut ways = 0;

    for order in orders {
        if !visited.insert(order.clone()) {
            continue;
        }

        ways += 1;
        let mut queue = VecDeque::from([order]);

        while let Some(text) = queue.pop_front() {
            for turn in TURNS {
                let turned: String = turn.iter().map(|place| text.as_bytes()[*place] as char).collect();

                if visited.insert(turned.clone()) {
                    queue.push_back(turned);
                }
            }
        }
    }

    println!("{ways}");
}
