use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (red, green) = read_pair();
    let least = red.min(green) as usize;
    let mut ways = vec![0; least + 1];
    let mut used = 0;
    let mut level = 1;
    ways[0] = 1;

    while used + level <= red + green {
        used += level;

        for taken in (level as usize..=least).rev() {
            ways[taken] = (ways[taken] + ways[taken - level as usize]) % MODULO;
        }

        level += 1;
    }

    let from = (used - red.max(green)).max(0);
    println!("{}", ways[from as usize..].iter().sum::<i64>() % MODULO);
}
