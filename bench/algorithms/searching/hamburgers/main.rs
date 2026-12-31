use shared::{read_int, read_ints, read_text};

fn main() {
    let recipe = read_text();
    let needed = ['B', 'S', 'C'].map(|kind| recipe.matches(kind).count() as i64);
    let kitchen = read_ints();
    let prices = read_ints();
    let rubles = read_int();
    let cost = |count: i64| -> i64 {
        (0..3).map(|index| (needed[index] * count - kitchen[index]).max(0) * prices[index]).sum()
    };

    let mut low = 0;
    let mut high = 10_000_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if cost(middle) <= rubles {
            low = middle;
        } else {
            high = middle;
        }
    }

    println!("{low}");
}
