use shared::read_ints;

fn happiest(rows: &[Vec<i64>], order: &mut Vec<usize>) -> i64 {
    if order.len() == 5 {
        let both = |one: usize, other: usize| rows[order[one]][order[other]] + rows[order[other]][order[one]];

        return both(0, 1) + both(1, 2) + 2 * both(2, 3) + 2 * both(3, 4);
    }

    let mut best = 0;

    for person in 0..5 {
        if !order.contains(&person) {
            order.push(person);
            best = best.max(happiest(rows, order));
            order.pop();
        }
    }

    best
}

fn main() {
    let rows: Vec<Vec<i64>> = (0..5).map(|_| read_ints()).collect();
    println!("{}", happiest(&rows, &mut Vec::new()));
}
