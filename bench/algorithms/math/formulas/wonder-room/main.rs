use shared::read_triple;

fn best_room(students: i64, first: i64, second: i64) -> (i64, i64) {
    let needed = 6 * students;

    if first * second >= needed {
        return (first, second);
    }
    if first > second {
        let (other, one) = best_room(students, second, first);

        return (one, other);
    }

    let mut best = (first, needed);
    let mut one = first;

    loop {
        let other = second.max((needed + one - 1) / one);

        if one * other < best.0 * best.1 {
            best = (one, other);
        }
        if one * one >= needed {
            return best;
        }

        one += 1;
    }
}

fn main() {
    let (students, a, b) = read_triple();
    let (one, other) = best_room(students, a, b);
    println!("{}\n{} {}", one * other, one, other);
}
