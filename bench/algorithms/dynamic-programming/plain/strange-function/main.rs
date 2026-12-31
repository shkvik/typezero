use shared::read_pair;

const MODULO: i64 = 998_244_353;

fn partitions(size: usize, is_triangular: bool) -> i64 {
    let mut ways = vec![0; size + 1];
    ways[0] = 1;

    for index in 1..=size {
        let part = if is_triangular { index * (index + 1) / 2 } else { index };

        for sum in part..=size {
            ways[sum] = (ways[sum] + ways[sum - part]) % MODULO;
        }
    }

    ways[1..].iter().sum::<i64>() % MODULO
}

struct Search {
    size: usize,
    times: i64,
}

impl Search {
    /// If the shortest sequence that ends with these counts is short enough.
    fn is_possible(&self, counts: &[usize]) -> bool {
        let mut list = counts.to_vec();

        for _ in 1..self.times {
            let sum: usize = list.iter().enumerate().map(|(index, count)| (index + 1) * count).sum();

            if sum > self.size {
                return false;
            }

            let mut next: Vec<usize> =
                list.iter().enumerate().flat_map(|(index, count)| vec![index + 1; *count]).collect();
            if next.len() == 1 {
                return true;
            }

            next.reverse();
            list = next;
        }

        list.iter().sum::<usize>() <= self.size
    }

    fn found(&self, counts: &mut Vec<usize>) -> i64 {
        let last = counts.last().copied().unwrap_or(usize::MAX);
        let mut found = 0;

        for count in 1..=last {
            counts.push(count);
            let is_possible = self.is_possible(counts);

            if is_possible {
                found += 1 + self.found(counts);
            }

            counts.pop();

            if !is_possible {
                break;
            }
        }

        found
    }
}

fn main() {
    let (size, times) = read_pair();
    let size = size as usize;

    if times <= 2 {
        println!("{}", partitions(size, times == 2));
    } else {
        println!("{}", Search { size, times }.found(&mut Vec::new()) % MODULO);
    }
}
