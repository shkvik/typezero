use std::collections::HashMap;

pub struct Solution;

impl Solution {
    pub fn cross_river(limit: i64, weights: Vec<i64>) -> Vec<i64> {
        let modulo = 1_000_000_007;
        let all_light = weights.iter().filter(|weight| **weight == 50).count() as i64;
        let all_heavy = weights.len() as i64 - all_light;
        let key_of = |light: i64, heavy: i64, is_here: bool| format!("{light} {heavy} {is_here}");
        let mut choices: Vec<Vec<i64>> = vec![vec![1]];

        for size in 1..=weights.len() {
            let mut row = vec![1; size + 1];

            for taken in 1..size {
                row[taken] = (choices[size - 1][taken] + choices[size - 1][taken - 1]) % modulo;
            }

            choices.push(row);
        }

        let start = key_of(all_light, all_heavy, true);
        let mut queue = vec![(all_light, all_heavy, true)];
        let mut rides: HashMap<String, i64> = HashMap::from([(start.clone(), 0)]);
        let mut ways: HashMap<String, i64> = HashMap::from([(start, 1)]);
        let mut at = 0;

        while at < queue.len() {
            let (here_light, here_heavy, is_here) = queue[at];
            let key = key_of(here_light, here_heavy, is_here);
            let (rides_here, ways_here) = (rides[&key], ways[&key]);
            let (light, heavy, sign) = if is_here {
                (here_light, here_heavy, -1)
            } else {
                (all_light - here_light, all_heavy - here_heavy, 1)
            };

            at += 1;

            for first in 0..=light {
                for second in 0..=heavy {
                    let weight = first * 50 + second * 100;
                    if weight == 0 || weight > limit {
                        continue;
                    }

                    let next = (
                        here_light + sign * first,
                        here_heavy + sign * second,
                        !is_here,
                    );
                    let next_key = key_of(next.0, next.1, next.2);
                    let known = rides.get(&next_key).copied();

                    if known.is_none() {
                        rides.insert(next_key.clone(), rides_here + 1);
                        queue.push(next);
                    }
                    if known.is_none() || known == Some(rides_here + 1) {
                        let first_ways = choices[light as usize][first as usize];
                        let second_ways = choices[heavy as usize][second as usize];
                        let boats = first_ways * second_ways % modulo;
                        let before = ways.get(&next_key).copied().unwrap_or(0);

                        ways.insert(next_key, (before + ways_here * boats) % modulo);
                    }
                }
            }
        }

        let last = key_of(0, 0, false);

        vec![
            rides.get(&last).copied().unwrap_or(-1),
            ways.get(&last).copied().unwrap_or(0),
        ]
    }
}
