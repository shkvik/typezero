use shared::read_pair;

const MOST: i64 = 4_000_000_000;

fn choose_table() -> Vec<Vec<i64>> {
    let mut table = vec![vec![0; 20]; 20];

    for row in 0..20 {
        table[row][0] = 1;

        for taken in 1..=row {
            table[row][taken] = table[row - 1][taken - 1] + table[row - 1][taken];
        }
    }

    table
}

/// The strings of a length where each digit can still be used so many times.
fn count(choose: &[Vec<i64>], left: &[usize], length: usize) -> i64 {
    let mut ways = vec![0; length + 1];
    ways[0] = 1;

    for room in left {
        let mut next = vec![0; length + 1];

        for used in 0..=length {
            for added in 0..=(length - used).min(*room) {
                let sum = (ways[used] * choose[length - used][added]).min(MOST);
                next[used + added] = (next[used + added] + sum).min(MOST);
            }
        }

        ways = next;
    }

    ways[length]
}

fn main() {
    let (wanted, most) = read_pair();
    let choose = choose_table();
    let mut left = vec![most as usize; 16];
    let mut rank = wanted;
    let mut length = 1;
    left[1] -= 1;

    loop {
        let own = 15 * count(&choose, &left, length - 1);

        if own >= rank {
            break;
        }

        rank -= own;
        length += 1;
    }

    left[1] += 1;
    let mut answer = String::new();

    for place in 0..length {
        for digit in (place == 0) as usize..16 {
            if left[digit] == 0 {
                continue;
            }

            left[digit] -= 1;
            let own = count(&choose, &left, length - place - 1);

            if own >= rank {
                answer.push(char::from_digit(digit as u32, 16).unwrap());
                break;
            }

            rank -= own;
            left[digit] += 1;
        }
    }

    println!("{answer}");
}
