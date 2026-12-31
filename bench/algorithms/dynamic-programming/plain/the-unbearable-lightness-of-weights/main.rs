use shared::{read_int, read_ints};
use std::collections::BTreeMap;

fn main() {
    let count = read_int() as usize;
    let mut amounts: BTreeMap<usize, usize> = BTreeMap::new();

    for mass in read_ints() {
        *amounts.entry(mass as usize).or_insert(0) += 1;
    }
    if amounts.len() <= 2 {
        println!("{count}");

        return;
    }

    // The sets of so many weights with such a sum; two are the same as many.
    let most = 100 * count;
    let mut ways = vec![vec![0; most + 1]; count + 1];
    ways[0][0] = 1;

    for (mass, amount) in &amounts {
        for taken in (1..=count).rev() {
            for sum in (*mass..=most).rev() {
                let mut total = ways[taken][sum];

                for same in 1..=*amount.min(&taken) {
                    if same * mass > sum || total >= 2 {
                        break;
                    }

                    total += ways[taken - same][sum - same * mass];
                }

                ways[taken][sum] = total.min(2);
            }
        }
    }

    let known =
        |mass: usize, amount: usize| (1..=amount).filter(|taken| ways[*taken][taken * mass] == 1).max();
    println!("{}", amounts.iter().filter_map(|(mass, amount)| known(*mass, *amount)).max().unwrap_or(0));
}
