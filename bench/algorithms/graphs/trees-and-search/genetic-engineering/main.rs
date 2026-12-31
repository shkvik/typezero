use shared::{read_pair, read_text};

const MODULO: i64 = 1_000_000_009;
const MOST: usize = 10;

fn main() {
    let (length, count) = read_pair();
    let words: Vec<String> = (0..count).map(|_| read_text()).collect();
    let mut prefixes = vec![""];

    for word in &words {
        prefixes.extend((1..=word.len()).map(|size| &word[..size]));
    }

    prefixes.sort();
    prefixes.dedup();
    // The longest known end of a text.
    let node_of =
        |text: &str| (0..=text.len()).find_map(|start| prefixes.binary_search(&&text[start..]).ok()).unwrap();
    let goals: Vec<[usize; 4]> = prefixes
        .iter()
        .map(|prefix| ["A", "C", "G", "T"].map(|letter| node_of(&format!("{prefix}{letter}"))))
        .collect();
    let covers: Vec<usize> = prefixes
        .iter()
        .map(|prefix| {
            let ends = words.iter().filter(|word| prefix.ends_with(word.as_str()));
            ends.map(|word| word.len()).max().unwrap_or(0)
        })
        .collect();
    // The ways by the known end and the number of the last letters that are not covered yet.
    let mut ways = vec![[0; MOST + 1]; prefixes.len()];
    ways[0][0] = 1;

    for _ in 0..length {
        let mut next = vec![[0; MOST + 1]; prefixes.len()];

        for (node, row) in ways.iter().enumerate() {
            for (open, sum) in row.iter().enumerate().filter(|(_, sum)| **sum > 0) {
                for goal in goals[node] {
                    if covers[goal] > open {
                        next[goal][0] += sum % MODULO;
                    } else if open < MOST {
                        next[goal][open + 1] += sum % MODULO;
                    }
                }
            }
        }

        ways = next;
    }

    println!("{}", ways.iter().map(|row| row[0] % MODULO).sum::<i64>() % MODULO);
}
