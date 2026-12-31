use shared::read_pair;

const WAYS: [(i64, i64); 3] = [(2, 2), (1, 12), (0, 22)];

fn main() {
    let (mut large, mut small) = read_pair();
    let mut turn = 0;

    loop {
        let fits = |way: &&(i64, i64)| way.0 <= large && way.1 <= small;
        let way = if turn == 0 { WAYS.iter().find(fits) } else { WAYS.iter().rev().find(fits) };
        let Some(way) = way else {
            break;
        };

        large -= way.0;
        small -= way.1;
        turn = 1 - turn;
    }

    println!("{}", if turn == 0 { "Hanako" } else { "Ciel" });
}
