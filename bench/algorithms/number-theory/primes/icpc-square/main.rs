use shared::read_triple;

fn smallest_factor(value: i64) -> i64 {
    let mut factor = 2;

    while factor * factor <= value {
        if value % factor == 0 {
            return factor;
        }

        factor += 1;
    }

    value
}

fn highest(floors: i64, reach: i64) -> i64 {
    if floors == 1 || reach == 0 {
        return 1;
    }

    let top = floors.min(2 * reach);

    if top % 2 == 0 || top - top / smallest_factor(top) <= reach {
        top
    } else {
        top - 1
    }
}

fn main() {
    let (floors, reach, start) = read_triple();
    println!("{}", start * highest(floors / start, reach / start));
}
