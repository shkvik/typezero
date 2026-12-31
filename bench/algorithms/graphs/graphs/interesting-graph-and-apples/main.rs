use shared::read_pair;

struct Graph {
    degrees: Vec<usize>,
    parts: Vec<usize>,
}

impl Graph {
    /// Tells if the edge joins two parts.
    fn join(&mut self, from: usize, to: usize) -> bool {
        let (own, other) = (self.parts[from], self.parts[to]);
        self.degrees[from] += 1;
        self.degrees[to] += 1;

        for part in self.parts.iter_mut().filter(|part| **part == other) {
            *part = own;
        }

        own != other
    }

    /// The edges that make one cycle of the paths.
    fn complete(&mut self) -> Vec<String> {
        let count = self.parts.len();
        let mut added = Vec::new();

        for from in 0..count {
            for to in from + 1..count {
                let is_free = self.degrees[from] < 2 && self.degrees[to] < 2;

                if is_free && self.parts[from] != self.parts[to] {
                    self.join(from, to);
                    added.push(format!("{} {}", from + 1, to + 1));
                }
            }
        }

        let ends: Vec<usize> = (0..count).flat_map(|vertex| vec![vertex; 2 - self.degrees[vertex]]).collect();

        if let [first, last] = ends[..] {
            added.push(format!("{} {}", first + 1, last + 1));
        }

        added
    }
}

fn main() {
    let (count, edges) = read_pair();
    let mut graph = Graph { degrees: vec![0; count as usize], parts: (0..count as usize).collect() };
    let mut cycles = 0;

    for _ in 0..edges {
        let (from, to) = read_pair();
        cycles += !graph.join(from as usize - 1, to as usize - 1) as i64;
    }

    let is_ring = cycles == 1 && edges == count;

    if graph.degrees.iter().any(|degree| *degree > 2) || cycles > 0 && !is_ring {
        println!("NO");

        return;
    }

    let added = graph.complete();
    println!("YES\n{}", added.len());

    for edge in added {
        println!("{edge}");
    }
}
