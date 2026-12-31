use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int();
    let mut row = vec![1];

    for _ in 0..size {
        let mut next = vec![row[row.len() - 1]];

        for (index, own) in row.iter().enumerate() {
            next.push((next[index] + own) % MODULO);
        }

        row = next;
    }

    println!("{}", (row[row.len() - 1] - row[0] + MODULO) % MODULO);
}
