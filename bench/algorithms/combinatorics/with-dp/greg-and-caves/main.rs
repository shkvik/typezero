use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (rows, columns) = read_pair();
    let (rows, width) = (rows as usize, columns as usize);
    let mut shapes = vec![vec![0; width + 1]; rows + 1];

    for height in 1..=rows {
        let mut sum = 0;
        let mut double = 0;

        for own in 2..=width {
            sum = (sum + shapes[height - 1][own]) % MODULO;
            double = (double + sum) % MODULO;
            shapes[height][own] = (double + 1) % MODULO;
        }
    }

    let mut total = 0;

    for row in 1..=rows {
        for own in 2..=width {
            let below = shapes[rows - row + 1][own] - shapes[rows - row][own] + MODULO;
            let ways = shapes[row][own] * (below % MODULO) % MODULO;
            total = (total + ways * (width - own + 1) as i64) % MODULO;
        }
    }

    println!("{total}");
}
