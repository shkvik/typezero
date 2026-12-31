use shared::read_triple;

fn main() {
    let (size, degree, modulo) = read_triple();
    let (size, degree) = (size as usize, degree as usize);
    let mut choose = vec![vec![0; size + 1]; size + 1];

    for row in 0..=size {
        choose[row][0] = 1 % modulo;

        for taken in 1..=row {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
        }
    }

    // The trees where labels grow from the root, by the size and the children of the root.
    let mut ways = vec![vec![0; degree + 1]; size + 1];
    let mut inner = vec![0, 1 % modulo];
    ways[1][0] = 1 % modulo;

    for whole in 2..=size {
        for part in 1..whole {
            let share = choose[whole - 2][part - 1] * inner[part] % modulo;

            for children in 1..=degree {
                ways[whole][children] =
                    (ways[whole][children] + ways[whole - part][children - 1] * share) % modulo;
            }
        }

        inner.push(ways[whole][..degree].iter().sum::<i64>() % modulo);
    }

    let mut trees = 0;

    for above in 0..size {
        for up in 0..=degree {
            for down in (0..=degree - up).filter(|down| *down != 1) {
                trees = (trees + ways[above + 1][up] * ways[size - above][down]) % modulo;
            }
        }
    }

    println!("{}", (2 * size * (size - 1)) as i64 % modulo * trees % modulo);
}
