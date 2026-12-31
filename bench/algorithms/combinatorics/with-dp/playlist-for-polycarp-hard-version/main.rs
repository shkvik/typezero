use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

/// Puts one more song into the sets of so many songs with such times.
fn take(more: &mut [i64], less: &[i64], time: usize) {
    for (cell, own) in more.iter_mut().skip(time).zip(less) {
        *cell = (*cell + own) % MODULO;
    }
}

/// The orders of so many songs of each genre by the genre of the last one, where no neighbours are the same.
fn orders_of(sizes: [usize; 3]) -> Vec<Vec<Vec<[i64; 3]>>> {
    let [a, b, c] = sizes;
    let mut orders = vec![vec![vec![[0i64; 3]; c + 1]; b + 1]; a + 1];

    for x in 0..=a {
        for y in 0..=b {
            for z in 0..=c {
                if x + y + z == 1 {
                    orders[x][y][z] = [x as i64, y as i64, z as i64];
                    continue;
                }

                let mut own = [0; 3];

                if x > 0 {
                    own[0] = (orders[x - 1][y][z][1] + orders[x - 1][y][z][2]) % MODULO;
                }
                if y > 0 {
                    own[1] = (orders[x][y - 1][z][0] + orders[x][y - 1][z][2]) % MODULO;
                }
                if z > 0 {
                    own[2] = (orders[x][y][z - 1][0] + orders[x][y][z - 1][1]) % MODULO;
                }

                orders[x][y][z] = own;
            }
        }
    }

    orders
}

fn main() {
    let (songs, total) = read_pair();
    let mut lists: Vec<Vec<usize>> = vec![Vec::new(); 3];

    for _ in 0..songs {
        let (time, genre) = read_pair();
        lists[genre as usize - 1].push(time as usize);
    }

    let sizes = [lists[0].len(), lists[1].len(), lists[2].len()];
    let width = total as usize + 1;
    let mut both = vec![vec![vec![0; width]; sizes[1] + 1]; sizes[0] + 1];
    let mut alone = vec![vec![0; width]; sizes[2] + 1];
    both[0][0][0] = 1;
    alone[0][0] = 1;

    for time in &lists[0] {
        for row in (1..=sizes[0]).rev() {
            let (less, more) = both.split_at_mut(row);
            take(&mut more[0][0], &less[row - 1][0], *time);
        }
    }

    for time in &lists[1] {
        for row in &mut both {
            for column in (1..=sizes[1]).rev() {
                let (less, more) = row.split_at_mut(column);
                take(&mut more[0], &less[column - 1], *time);
            }
        }
    }

    for time in &lists[2] {
        for row in (1..=sizes[2]).rev() {
            let (less, more) = alone.split_at_mut(row);
            take(&mut more[0], &less[row - 1], *time);
        }
    }

    let factorials = Factorials::new(songs, MODULO);
    let mut answer = 0;

    for (x, plane) in orders_of(sizes).iter().enumerate() {
        for (y, line) in plane.iter().enumerate() {
            let mixed = factorials.of(x as i64) * factorials.of(y as i64) % MODULO;

            for (z, own) in line.iter().enumerate() {
                let orders = own.iter().sum::<i64>() % MODULO;

                if orders == 0 {
                    continue;
                }

                let pairs = both[x][y].iter().zip(alone[z].iter().rev());
                let ways = pairs.fold(0, |ways, (one, other)| (ways + one * other) % MODULO);
                let arranged = mixed * factorials.of(z as i64) % MODULO;
                answer = (answer + orders * arranged % MODULO * ways) % MODULO;
            }
        }
    }

    println!("{answer}");
}
