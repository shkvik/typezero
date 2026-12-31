use shared::{read_triple, Factorials, Series};

const MODULO: i64 = 998_244_353;

/// The product of x + number for all the numbers of a range.
fn rising(series: &Series, from: i64, to: i64) -> Vec<i64> {
    if from > to {
        return vec![1];
    }
    if from == to {
        return vec![from, 1];
    }

    let middle = (from + to) / 2;
    let size = (to - from + 2) as usize;
    series.product(&rising(series, from, middle), &rising(series, middle + 1, to), size.next_power_of_two())
}

fn main() {
    let (bags, front, back) = read_triple();
    let picks = front + back - 2;

    if front == 0 || back == 0 || picks > bags - 1 {
        println!("0");

        return;
    }

    let series = Series::new(2 * (bags as usize + 1).next_power_of_two(), MODULO);
    let cycles = rising(&series, 0, bags - 2)[picks as usize];
    println!("{}", cycles * Factorials::new(picks, MODULO).choose(picks, front - 1) % MODULO);
}
