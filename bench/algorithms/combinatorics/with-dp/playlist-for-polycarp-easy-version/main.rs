use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (songs, total) = read_pair();
    let list: Vec<(i64, i64)> = (0..songs).map(|_| read_pair()).collect();
    let mut ways = vec![[0; 4]; 1 << songs];
    ways[0][0] = 1;
    let mut answer = 0;

    for mask in 0..1usize << songs {
        let taken = list.iter().enumerate().filter(|(index, _)| mask >> index & 1 == 1);
        let time: i64 = taken.map(|(_, song)| song.0).sum();

        for last in 0..4 {
            let count = ways[mask][last] % MODULO;

            if time == total {
                answer += count;
            }

            for (index, (_, genre)) in list.iter().enumerate() {
                if mask >> index & 1 == 0 && *genre as usize != last {
                    ways[mask | 1 << index][*genre as usize] += count;
                }
            }
        }
    }

    println!("{}", answer % MODULO);
}
