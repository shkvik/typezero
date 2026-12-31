use shared::read_int;

/// The paths that go only down.
fn straight(total: i64) -> i64 {
    let mut paths = 0;

    for nodes in 1..60 {
        let least = (1i64 << nodes) - 1;

        if least > total {
            break;
        }

        let mut rest = total % least;

        for length in (1..nodes).rev() {
            let more = (1i64 << length) - 1;

            if rest >= more {
                rest -= more;
            }
        }

        paths += (rest == 0) as i64;
    }

    paths
}

/// The ways to take so many powers of two from both sides of the path that give the target.
fn choices(left: usize, right: usize, taken: usize, target: i64) -> i64 {
    let bits = left.max(right);

    if target % 2 != 0 || target >> (bits + 1) != 0 {
        return 0;
    }

    let mut calm = vec![0; taken + 1];
    let mut carried = vec![0; taken + 1];
    calm[0] = 1;

    for bit in 1..=bits {
        let wanted = target >> bit & 1;
        let most = (bit < left) as i64 + (bit < right) as i64;
        let mut next_calm = vec![0; taken + 1];
        let mut next_carried = vec![0; taken + 1];

        for own in 0..=most {
            let ways = if own == 1 { most } else { 1 };
            let source = if own % 2 == wanted { &calm } else { &carried };
            let is_calm = own == 0 || own == 1 && wanted == 1;
            let goal = if is_calm { &mut next_calm } else { &mut next_carried };

            for (place, count) in (own as usize..=taken).zip(source) {
                goal[place] += ways * count;
            }
        }

        (calm, carried) = (next_calm, next_carried);
    }

    calm[taken]
}

/// The paths that go down to both sides.
fn bent(total: i64) -> i64 {
    let mut paths = 0;

    for right in 1..52 {
        for left in 1..52 {
            let free = total - (1i64 << right) + 1;
            let share = (2i64 << left) + (2i64 << right) - 3;

            if free < share {
                break;
            }

            for taken in 0..=left + right - 2 {
                paths += choices(left, right, taken, free % share + taken as i64);
            }
        }
    }

    paths
}

fn main() {
    let total = read_int();
    println!("{}", straight(total) + bent(total));
}
