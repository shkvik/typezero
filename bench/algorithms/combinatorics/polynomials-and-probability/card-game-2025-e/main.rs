use shared::read_pair;

const MODULO: i64 = 998_244_353;

fn main() {
    let (suits, ranks) = read_pair();
    let size = ranks as usize;
    let mut paths = vec![0; size + 2];
    paths[0] = 1;

    for _ in 0..size {
        let mut next = vec![0; size + 2];

        for extra in 0..=size {
            let before = if extra > 0 { paths[extra - 1] } else { 0 };
            next[extra] = (before + paths[extra + 1]) % MODULO;
        }

        paths = next;
    }

    let mut ways = vec![0; size + 1];
    ways[0] = 1;

    for _ in 1..suits {
        ways = (0..=size)
            .map(|extra| (0..=extra).fold(0, |sum, own| (sum + ways[extra - own] * paths[own]) % MODULO))
            .collect();
    }

    println!("{}", ways.iter().zip(&paths).fold(0, |total, (count, own)| (total + count * own) % MODULO));
}
